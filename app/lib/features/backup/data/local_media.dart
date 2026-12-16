import 'dart:io';

import '../../../core/database/app_database.dart';
import '../domain/media_files.dart';

typedef LocalMedia = ({MediaKind kind, String name, String path, int size});

/// Foto lampiran dan rekaman suara yang filenya ada di perangkat ini.
Future<List<LocalMedia>> collectLocalMedia(AppDatabase db) async {
  final entries = await (db.select(
    db.journalEntries,
  )..where((e) => e.deletedAt.isNull())).get();
  final txs = await (db.select(
    db.transactions,
  )..where((t) => t.deletedAt.isNull())).get();
  final attachments = await (db.select(
    db.attachments,
  )..where((a) => a.deletedAt.isNull())).get();

  final entryIds = {for (final e in entries) e.id};
  final txIds = {for (final t in txs) t.id};
  final paths = <(MediaKind, String)>[
    for (final a in attachments)
      if (a.localPath != null &&
          (entryIds.contains(a.entryId) || txIds.contains(a.transactionId)))
        (MediaKind.photo, a.localPath!),
    for (final e in entries)
      if (e.audioPath != null) (MediaKind.voice, e.audioPath!),
  ];

  final found = <String, LocalMedia>{};
  for (final (kind, path) in paths) {
    final name = mediaName(path);
    final file = File(path);
    if (name == null || !await file.exists()) continue;
    found[name] = (
      kind: kind,
      name: name,
      path: path,
      size: await file.length(),
    );
  }
  return found.values.toList();
}
