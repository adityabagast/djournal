import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../../core/platform/network.dart';
import '../../../providers.dart';
import '../data/backup_service.dart';
import '../data/drive_media.dart';
import '../data/excel_report.dart';
import '../data/local_media.dart';
import '../domain/media_files.dart';

/// Folder dokumen app; null di web (tidak ada file media).
final mediaRootProvider = Provider<Future<String?> Function()>(
  (ref) =>
      () async =>
          kIsWeb ? null : (await getApplicationDocumentsDirectory()).path,
);

final meteredNetworkProvider = Provider<Future<bool> Function()>(
  (ref) => isNetworkMetered,
);

/// Media di perangkat, untuk perkiraan ukuran di kartu Drive.
final localMediaProvider = FutureProvider.autoDispose<List<LocalMedia>>(
  (ref) async =>
      kIsWeb ? const [] : collectLocalMedia(ref.watch(databaseProvider)),
);

const driveIncludeMediaKey = 'gdrive_include_media';
const driveWifiOnlyKey = 'gdrive_media_wifi_only';

/// Keduanya menyala kalau belum pernah diubah.
final driveIncludeMediaProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .watch(driveIncludeMediaKey)
      .map((v) => v != '0'),
);
final driveWifiOnlyProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .watch(driveWifiOnlyKey)
      .map((v) => v != '0'),
);

enum DriveJobKind { backup, restore }

enum DriveJobPhase { running, done, failed }

enum DriveJobError { offline, quota, noBackup, invalid, signIn, other }

DriveJobError driveJobError(Object e) {
  if (e is DriveJobError) return e;
  if (e is SocketException ||
      e is TimeoutException ||
      e is HandshakeException ||
      e is http.ClientException) {
    return DriveJobError.offline;
  }
  if (e is drive.DetailedApiRequestError) {
    final quota = e.errors.any((d) => d.reason == 'storageQuotaExceeded');
    if (quota) return DriveJobError.quota;
    if (e.status == 401) return DriveJobError.signIn;
  }
  if (e is FormatException || e is BackupFormatException) {
    return DriveJobError.invalid;
  }
  return DriveJobError.other;
}

@immutable
class DriveJob {
  const DriveJob({
    required this.kind,
    this.phase = DriveJobPhase.running,
    this.includeMedia = true,
    this.records = 0,
    this.dataDone = false,
    this.photos = 0,
    this.photoTotal = 0,
    this.voices = 0,
    this.voiceTotal = 0,
    this.waitingWifi = false,
    this.missing = 0,
    this.error,
  });

  final DriveJobKind kind;
  final DriveJobPhase phase;
  final bool includeMedia;

  /// Catatan + transaksi di cadangan ini.
  final int records;
  final bool dataDone;
  final int photos;
  final int photoTotal;
  final int voices;
  final int voiceTotal;

  /// Media tidak diunggah karena sedang memakai data seluler.
  final bool waitingWifi;

  /// Media yang tidak ditemukan di Drive saat memulihkan.
  final int missing;
  final DriveJobError? error;

  double get progress {
    final total = photoTotal + voiceTotal;
    if (total == 0) return dataDone ? 1 : 0.1;
    return (dataDone ? 0.2 : 0.05) + 0.8 * (photos + voices) / total;
  }

  DriveJob copyWith({
    DriveJobPhase? phase,
    bool? dataDone,
    int? photos,
    int? photoTotal,
    int? voices,
    int? voiceTotal,
    bool? waitingWifi,
    int? missing,
    DriveJobError? error,
  }) => DriveJob(
    kind: kind,
    phase: phase ?? this.phase,
    includeMedia: includeMedia,
    records: records,
    dataDone: dataDone ?? this.dataDone,
    photos: photos ?? this.photos,
    photoTotal: photoTotal ?? this.photoTotal,
    voices: voices ?? this.voices,
    voiceTotal: voiceTotal ?? this.voiceTotal,
    waitingWifi: waitingWifi ?? this.waitingWifi,
    missing: missing ?? this.missing,
    error: error ?? this.error,
  );
}

/// Cadangan terbaru di Drive, sudah diunduh dan siap dipulihkan.
typedef RestorePlan = ({
  String json,
  DateTime? createdAt,
  int records,
  List<MediaRef> media,
});

/// Cadangkan / pulihkan lewat Drive: data dulu, lalu foto, lalu suara.
class DriveJobController extends Notifier<DriveJob?> {
  /// Naik tiap ada job baru atau pembatalan; job lama berhenti sendiri.
  int _run = 0;

  @override
  DriveJob? build() => null;

  Future<void> backup({
    required List<int> bytes,
    required String fileName,
    required int records,
    required bool includeMedia,
    required bool wifiOnly,
  }) {
    return _start(
      DriveJob(
        kind: DriveJobKind.backup,
        includeMedia: includeMedia,
        records: records,
      ),
      (update, cancelled) async {
        var items = <LocalMedia>[];
        if (includeMedia) {
          items = await collectLocalMedia(ref.read(databaseProvider));
          update(
            (j) => j.copyWith(
              photoTotal: items.where((m) => m.kind == MediaKind.photo).length,
              voiceTotal: items.where((m) => m.kind == MediaKind.voice).length,
            ),
          );
        }
        final uploaded = await ref
            .read(googleDriveProvider.notifier)
            .backupToDrive(bytes: bytes, fileName: fileName);
        if (!uploaded) throw DriveJobError.signIn;
        update((j) => j.copyWith(dataDone: true));

        if (items.isEmpty) return;
        if (wifiOnly && await ref.read(meteredNetworkProvider)()) {
          update((j) => j.copyWith(waitingWifi: true));
          return;
        }
        // Foto dulu, lalu suara (urutan yang sama dengan daftar progres).
        items.sort((a, b) => a.kind.index.compareTo(b.kind.index));
        await (await _store()).upload(
          items,
          onDone: (kind) => update((j) => _count(j, kind)),
          isCancelled: cancelled,
        );
      },
    );
  }

  /// Unduh cadangan terbaru. Melempar [DriveJobError].
  Future<RestorePlan> prepareRestore() async {
    try {
      final service = ref.read(googleDriveServiceProvider);
      final latest = await service.getLatestBackup();
      if (latest?.id == null) throw DriveJobError.noBackup;
      final bytes = await service.downloadFile(latest!.id!);
      final json = bytes == null ? null : extractRawBackupJsonFromExcel(bytes);
      if (json == null) throw DriveJobError.invalid;
      final summary = summarizeBackup(json);
      return (
        json: json,
        createdAt: latest.createdTime?.toLocal(),
        records: summary.records,
        media: summary.media,
      );
    } catch (e) {
      debugPrint('Restore from Drive error: ${e.runtimeType}');
      throw driveJobError(e);
    }
  }

  Future<void> restore(RestorePlan plan, {required bool includeMedia}) {
    final refs = includeMedia ? [...plan.media] : <MediaRef>[];
    refs.sort((a, b) => a.kind.index.compareTo(b.kind.index));
    return _start(
      DriveJob(
        kind: DriveJobKind.restore,
        includeMedia: includeMedia,
        records: plan.records,
        photoTotal: refs.where((m) => m.kind == MediaKind.photo).length,
        voiceTotal: refs.where((m) => m.kind == MediaKind.voice).length,
      ),
      (update, cancelled) async {
        final root = await ref.read(mediaRootProvider)();
        await BackupService(ref.read(databaseProvider))
            .importJson(plan.json, mediaRoot: root);
        update((j) => j.copyWith(dataDone: true));
        if (root == null || refs.isEmpty) return;
        final missing = await (await _store()).download(
          refs,
          root: root,
          onDone: (kind) => update((j) => _count(j, kind)),
          isCancelled: cancelled,
        );
        update((j) => j.copyWith(missing: missing));
      },
    );
  }

  void cancel() {
    _run++;
    state = null;
  }

  Future<DriveMediaStore> _store() async {
    final api = await ref.read(googleDriveServiceProvider).api();
    if (api == null) throw DriveJobError.signIn;
    return DriveMediaStore(api);
  }

  static DriveJob _count(DriveJob j, MediaKind kind) => kind == MediaKind.photo
      ? j.copyWith(photos: j.photos + 1)
      : j.copyWith(voices: j.voices + 1);

  Future<void> _start(
    DriveJob job,
    Future<void> Function(
      void Function(DriveJob Function(DriveJob)) update,
      bool Function() cancelled,
    )
    work,
  ) async {
    final run = ++_run;
    bool cancelled() => run != _run;
    void update(DriveJob Function(DriveJob) change) {
      if (!cancelled()) state = change(state!);
    }

    state = job;
    try {
      await work(update, cancelled);
      update((j) => j.copyWith(phase: DriveJobPhase.done));
    } on DriveJobCancelled {
      // state sudah dikosongkan oleh cancel().
    } catch (e) {
      // Hanya jenis error: pesannya bisa memuat isi data.
      debugPrint('Drive job error: ${e.runtimeType}');
      update(
        (j) => j.copyWith(phase: DriveJobPhase.failed, error: driveJobError(e)),
      );
    } finally {
      if (!cancelled()) ref.invalidate(localMediaProvider);
    }
  }
}

final driveJobProvider = NotifierProvider<DriveJobController, DriveJob?>(
  DriveJobController.new,
);
