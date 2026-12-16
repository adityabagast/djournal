import 'dart:io';

import 'package:googleapis/drive/v3.dart' as drive;

import '../domain/media_files.dart';
import 'drive_backup_folder.dart';
import 'local_media.dart';

class DriveJobCancelled implements Exception {}

typedef DriveFile = ({String id, int size});

/// Foto dan suara di folder Nyawtat/Lampiran, satu file Drive per file media.
class DriveMediaStore {
  DriveMediaStore(this._api);

  final drive.DriveApi _api;

  /// File yang sudah ada di Drive, per nama.
  Future<Map<String, DriveFile>> list() async {
    final folderId = await findMediaFolder(_api);
    if (folderId == null) return {};
    final files = <String, DriveFile>{};
    String? page;
    do {
      final res = await _api.files.list(
        q: "'$folderId' in parents and trashed = false",
        pageSize: 1000,
        pageToken: page,
        $fields: 'nextPageToken, files(id, name, size)',
      );
      for (final f in res.files ?? const <drive.File>[]) {
        files[f.name!] = (id: f.id!, size: int.tryParse(f.size ?? '') ?? -1);
      }
      page = res.nextPageToken;
    } while (page != null);
    return files;
  }

  /// Unggah media yang belum ada di Drive. [onDone] dipanggil per file,
  /// termasuk yang dilewati.
  Future<void> upload(
    List<LocalMedia> items, {
    required void Function(MediaKind) onDone,
    required bool Function() isCancelled,
  }) async {
    if (items.isEmpty) return;
    final existing = await list();
    final folderId = await ensureMediaFolder(_api);
    for (final item in items) {
      if (isCancelled()) throw DriveJobCancelled();
      final old = existing[item.name];
      if (old == null || old.size != item.size) {
        final media = drive.Media(File(item.path).openRead(), item.size);
        if (old == null) {
          await _api.files.create(
            drive.File()
              ..name = item.name
              ..parents = [folderId],
            uploadMedia: media,
          );
        } else {
          await _api.files.update(drive.File(), old.id, uploadMedia: media);
        }
      }
      onDone(item.kind);
    }
  }

  /// Unduh media [refs] yang belum ada di [root]. Mengembalikan jumlah file
  /// yang tidak ditemukan di Drive.
  Future<int> download(
    List<MediaRef> refs, {
    required String root,
    required void Function(MediaKind) onDone,
    required bool Function() isCancelled,
  }) async {
    if (refs.isEmpty) return 0;
    final remote = await list();
    var missing = 0;
    for (final ref in refs) {
      if (isCancelled()) throw DriveJobCancelled();
      final target = File(mediaPath(root, ref.kind, ref.name));
      if (!await target.exists()) {
        final file = remote[ref.name];
        if (file == null) {
          missing++;
        } else {
          await _save(file.id, target);
        }
      }
      onDone(ref.kind);
    }
    return missing;
  }

  /// Tulis ke file sementara dulu, supaya unduhan putus tidak meninggalkan
  /// file rusak yang dianggap sudah ada.
  Future<void> _save(String id, File target) async {
    final res = await _api.files.get(
      id,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;
    await target.parent.create(recursive: true);
    final part = File('${target.path}.part');
    try {
      final sink = part.openWrite();
      try {
        await sink.addStream(res.stream);
      } finally {
        await sink.close();
      }
      await part.rename(target.path);
    } finally {
      if (await part.exists()) await part.delete();
    }
  }
}
