import 'dart:convert';
import 'dart:io';

import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/core/database/database_providers.dart';
import 'package:djournal/features/backup/data/backup_service.dart';
import 'package:djournal/features/backup/data/drive_media.dart';
import 'package:djournal/features/backup/data/google_drive_service.dart';
import 'package:djournal/features/backup/data/local_media.dart';
import 'package:djournal/features/backup/domain/media_files.dart';
import 'package:djournal/features/backup/providers/drive_job_controller.dart';
import 'package:djournal/features/backup/providers/google_drive_providers.dart';
import 'package:djournal/features/journal/data/journal_repository.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;

const _json = {'content-type': 'application/json; charset=utf-8'};

/// Drive tiruan: folder Lampiran sudah ada, berisi [files] (nama → isi).
class _FakeDrive {
  _FakeDrive([Map<String, String>? files]) : files = files ?? {};

  final Map<String, String> files;
  var uploads = 0;

  late final api = drive.DriveApi(
    MockClient((req) async {
      final q = req.url.queryParameters['q'] ?? '';
      if (req.method == 'GET' && q.contains('appProperties')) {
        return _reply({
          'files': [
            {'id': 'lampiran'},
          ],
        });
      }
      if (req.method == 'GET' && q.contains('in parents')) {
        return _reply({
          'files': [
            for (final e in files.entries)
              {'id': e.key, 'name': e.key, 'size': '${e.value.length}'},
          ],
        });
      }
      if (req.method == 'GET') {
        final id = req.url.pathSegments.last;
        return http.Response(
          files[id]!,
          200,
          headers: {'content-type': 'application/octet-stream'},
        );
      }
      uploads++;
      return _reply({'id': 'baru'});
    }),
  );

  static http.Response _reply(Object body) =>
      http.Response(jsonEncode(body), 200, headers: _json);
}

class _SignedInService implements GoogleDriveService {
  _SignedInService(this.drive_);
  final _FakeDrive drive_;

  @override
  Future<drive.DriveApi?> api() async => drive_.api;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UploadOk extends GoogleDriveController {
  @override
  GoogleDriveInfo build() => const GoogleDriveInfo(email: 'a@contoh.id');

  @override
  Future<bool> backupToDrive({
    required List<int> bytes,
    required String fileName,
  }) async => true;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late Directory root;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    root = await Directory.systemTemp.createTemp('nyawtat_media');
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  /// Satu catatan dengan satu foto dan satu rekaman di folder [root].
  Future<void> seed(AppDatabase target) async {
    final photo = File(mediaPath(root.path, MediaKind.photo, 'att_1.jpg'));
    final voice = File(mediaPath(root.path, MediaKind.voice, '1_a.m4a'));
    for (final f in [photo, voice]) {
      await f.parent.create(recursive: true);
      await f.writeAsString('dummy');
    }
    await JournalRepository(target).saveEntry(
      entryDate: '2026-12-01',
      entryTime: null,
      mood: null,
      title: 'Dummy',
      body: null,
      tags: const [],
    );
    final entry = await target.select(target.journalEntries).getSingle();
    await (target.update(target.journalEntries))
        .write(JournalEntriesCompanion(audioPath: Value(voice.path)));
    final now = DateTime.now().toUtc();
    await target
        .into(target.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: 'att-1',
            createdAt: now,
            updatedAt: now,
            entryId: Value(entry.id),
            localPath: Value(photo.path),
            mimeType: 'image/jpeg',
            sizeBytes: 5,
          ),
        );
  }

  test('nama file dari path HP lain; nama berbahaya ditolak', () {
    expect(mediaName('/data/user/0/app_flutter/attachments/a.jpg'), 'a.jpg');
    expect(mediaName(r'C:\Users\x\voice_notes\b.m4a'), 'b.m4a');
    expect(mediaName('/x/..'), isNull);
    expect(mediaName('/x/.tersembunyi'), isNull);
    expect(mediaName(null), isNull);
  });

  test('lampiran ikut cadangan, path dipindah ke folder HP baru', () async {
    await seed(db);
    final json = await BackupService(db).exportJson();

    final summary = summarizeBackup(json);
    expect(summary.records, 1);
    expect(summary.media.map((m) => m.name), ['att_1.jpg', '1_a.m4a']);

    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await BackupService(other).importJson(json, mediaRoot: '/baru');

    final att = await other.select(other.attachments).getSingle();
    expect(att.localPath, mediaPath('/baru', MediaKind.photo, 'att_1.jpg'));
    final entry = await other.select(other.journalEntries).getSingle();
    expect(entry.audioPath, mediaPath('/baru', MediaKind.voice, '1_a.m4a'));
  });

  test('unggah melewati file yang sudah ada di Drive', () async {
    await seed(db);
    final fake = _FakeDrive({'att_1.jpg': 'dummy'});
    final done = <MediaKind>[];

    await DriveMediaStore(fake.api).upload(
      await collectLocalMedia(db),
      onDone: done.add,
      isCancelled: () => false,
    );

    expect(fake.uploads, 1);
    expect(done, hasLength(2));
  });

  test(
    'unduh menulis file yang belum ada dan menghitung yang hilang',
    () async {
      final fake = _FakeDrive({'att_9.jpg': 'isi'});

      final missing = await DriveMediaStore(fake.api).download(
        [
          (kind: MediaKind.photo, name: 'att_9.jpg'),
          (kind: MediaKind.voice, name: 'hilang.m4a'),
        ],
        root: root.path,
        onDone: (_) {},
        isCancelled: () => false,
      );

      expect(missing, 1);
      final file = File(p.join(root.path, 'attachments', 'att_9.jpg'));
      expect(await file.readAsString(), 'isi');
      expect(await File('${file.path}.part').exists(), isFalse);
    },
  );

  /// Job terakhir yang dilihat pendengar, sama seperti sheet di app.
  DriveJob? last;

  ProviderContainer container(_FakeDrive fake, {required bool metered}) {
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        googleDriveProvider.overrideWith(_UploadOk.new),
        googleDriveServiceProvider.overrideWithValue(_SignedInService(fake)),
        meteredNetworkProvider.overrideWithValue(() async => metered),
      ],
    );
    addTearDown(c.dispose);
    last = null;
    c.listen(driveJobProvider, (_, next) => last = next);
    return c;
  }

  Future<DriveJob> backup(ProviderContainer c, {required bool wifiOnly}) async {
    await c
        .read(driveJobProvider.notifier)
        .backup(
          bytes: const [1],
          fileName: 'dummy.xlsx',
          records: 1,
          includeMedia: true,
          wifiOnly: wifiOnly,
        );
    return last!;
  }

  test('hanya Wi-Fi + data seluler: data tersimpan, media ditunda', () async {
    await seed(db);
    final fake = _FakeDrive();

    final job = await backup(container(fake, metered: true), wifiOnly: true);

    expect(job.phase, DriveJobPhase.done);
    expect(job.waitingWifi, isTrue);
    expect(fake.uploads, 0);
  });

  test('di Wi-Fi: foto dan suara diunggah', () async {
    await seed(db);
    final fake = _FakeDrive();

    final job = await backup(container(fake, metered: false), wifiOnly: true);

    expect(job.phase, DriveJobPhase.done);
    expect((job.photos, job.voices), (1, 1));
    expect(fake.uploads, 2);
  });

  test('job kedua di sesi yang sama tetap jalan', () async {
    await seed(db);
    final fake = _FakeDrive();
    final c = container(fake, metered: false);

    await backup(c, wifiOnly: false);
    final job = await backup(c, wifiOnly: false);

    expect(job.phase, DriveJobPhase.done);
    expect(c.read(driveJobProvider.notifier), isNotNull);
  });

  test('batalkan: job dikosongkan, tidak ada unggahan lanjutan', () async {
    await seed(db);
    final fake = _FakeDrive();
    final c = container(fake, metered: false);

    final running = backup(c, wifiOnly: false);
    c.read(driveJobProvider.notifier).cancel();

    await expectLater(running, throwsA(anything));
    expect(last, isNull);
    expect(fake.uploads, 0);
  });
}
