import 'package:googleapis/drive/v3.dart' as drive;

const _folderName = 'Nyawtat';
const _folderMime = 'application/vnd.google-apps.folder';
const _excelMime =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

/// Penanda tersembunyi di folder buatan app, supaya folder tetap ditemukan
/// walau diganti nama atau dipindahkan user. Jangan diubah: folder lama tidak
/// akan dikenali lagi.
const _markerKey = 'nyawtat';
const _markerValue = 'backup';
const _mediaMarkerValue = 'media';
const _mediaFolderName = 'Lampiran';

Future<String?> findMediaFolder(drive.DriveApi api) =>
    _findFolder(api, _mediaMarkerValue);

/// Folder foto & suara di dalam folder backup; dibuat kalau belum ada.
Future<String> ensureMediaFolder(drive.DriveApi api) async {
  final existing = await findMediaFolder(api);
  if (existing != null) return existing;
  final parent = await _ensureBackupFolder(api);
  return _createFolder(
    api,
    _mediaFolderName,
    _mediaMarkerValue,
    parents: [parent],
  );
}

Future<String?> _findFolder(drive.DriveApi api, String marker) async {
  final found = await api.files.list(
    q:
        "appProperties has { key='$_markerKey' and value='$marker' } "
        "and mimeType = '$_folderMime' "
        "and 'me' in owners and trashed = false",
    orderBy: 'createdTime',
    pageSize: 1,
    $fields: 'files(id)',
  );
  return found.files?.firstOrNull?.id;
}

Future<String> _createFolder(
  drive.DriveApi api,
  String name,
  String marker, {
  List<String>? parents,
}) async {
  final created = await api.files.create(
    drive.File()
      ..name = name
      ..mimeType = _folderMime
      ..parents = parents
      ..appProperties = {_markerKey: marker},
    $fields: 'id',
  );
  return created.id!;
}

/// Id folder backup di akun Drive yang aktif; dibuat kalau belum ada.
/// Id tidak disimpan di HP supaya tetap benar saat ganti akun atau folder
/// dihapus.
Future<String> _ensureBackupFolder(drive.DriveApi api) async {
  return await _findFolder(api, _markerValue) ??
      await _createFolder(api, _folderName, _markerValue);
}

/// Unggah backup Excel ke folder Nyawtat. Kalau foldernya gagal disiapkan,
/// error diteruskan dan file tidak diunggah ke My Drive.
Future<drive.File> uploadBackupToFolder(
  drive.DriveApi api, {
  required List<int> bytes,
  required String fileName,
}) async {
  final folderId = await _ensureBackupFolder(api);
  return api.files.create(
    drive.File()
      ..name = fileName
      ..description = 'Cadangan data Nyawtat (Format Excel / Google Sheets)'
      ..mimeType = _excelMime
      ..parents = [folderId],
    uploadMedia: drive.Media(
      Stream.value(bytes),
      bytes.length,
      contentType: _excelMime,
    ),
    $fields: 'id, name, webViewLink, webContentLink, createdTime, size',
  );
}
