import 'dart:convert';

import 'package:path/path.dart' as p;

/// File media jurnal yang ikut cadangan Drive. Foto kartu dompet tidak
/// termasuk: hanya disimpan di HP.
enum MediaKind {
  photo('attachments'),
  voice('voice_notes');

  const MediaKind(this.folder);

  /// Folder di dalam folder dokumen app.
  final String folder;
}

typedef MediaRef = ({MediaKind kind, String name});

final _safeName = RegExp(r'^[A-Za-z0-9_\-][A-Za-z0-9_.\-]*$');

/// Nama file dari [path] (dari HP mana pun, pemisah `/` atau `\`), atau null
/// kalau namanya tidak aman dipakai menulis file.
String? mediaName(String? path) {
  if (path == null) return null;
  final name = path.split(RegExp(r'[/\\]')).last;
  return _safeName.hasMatch(name) ? name : null;
}

String mediaPath(String root, MediaKind kind, String name) =>
    p.join(root, kind.folder, name);

/// Path media di file cadangan dipetakan ke folder app di perangkat ini.
String? localizeMediaPath(String? path, MediaKind kind, String? root) {
  final name = mediaName(path);
  if (root == null || name == null) return path;
  return mediaPath(root, kind, name);
}

/// Isi cadangan: jumlah catatan + transaksi aktif, dan media yang dirujuk.
({int records, List<MediaRef> media}) summarizeBackup(String json) {
  final data = jsonDecode(json) as Map<String, dynamic>;

  Iterable<Map<String, dynamic>> alive(String key) =>
      ((data[key] as List?) ?? const []).cast<Map<String, dynamic>>().where(
        (row) => row['deletedAt'] == null,
      );

  final entries = alive('journalEntries').toList();
  final txs = alive('transactions').toList();
  final parents = {
    for (final row in [...entries, ...txs]) row['id'],
  };

  final media = <MediaRef>{};
  for (final a in alive('attachments')) {
    final name = mediaName(a['localPath'] as String?);
    final parent = a['entryId'] ?? a['transactionId'];
    if (name != null && parents.contains(parent)) {
      media.add((kind: MediaKind.photo, name: name));
    }
  }
  for (final e in entries) {
    final name = mediaName(e['audioPath'] as String?);
    if (name != null) media.add((kind: MediaKind.voice, name: name));
  }

  return (records: entries.length + txs.length, media: media.toList());
}
