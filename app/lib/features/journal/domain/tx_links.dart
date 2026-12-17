import '../../../core/database/app_database.dart';
import '../../../core/format.dart';

/// Tautan jurnal ↔ transaksi tidak disimpan: catatan dianggap menyebut
/// transaksi kalau tanggalnya sama dan isinya memuat catatan transaksi
/// (mis. "kopi") atau nominalnya ("28rb", "28.000").
bool entryMentionsTx(JournalEntry e, MoneyTx t) {
  if (e.entryDate != t.localDate || t.type == 'transfer') return false;
  final text = '${e.title ?? ''} ${e.body ?? ''}'.toLowerCase();
  if (text.trim().isEmpty) return false;
  bool has(String word) => RegExp(
    '(?<![\\p{L}\\p{N}])${RegExp.escape(word)}(?![\\p{L}\\p{N}])',
    unicode: true,
  ).hasMatch(text);
  final note = t.note?.trim().toLowerCase() ?? '';
  if (note.length >= 3 && has(note)) return true;
  final a = t.amount;
  final words = <String>[
    thousands(a),
    if (a >= 1000 && a % 1000 == 0) ...[
      '${a ~/ 1000}rb',
      '${a ~/ 1000}k',
      '${a ~/ 1000} ribu',
      '${a ~/ 1000}ribu',
    ],
    if (a >= 1000000 && a % 100000 == 0)
      '${(a / 1000000).toString().replaceAll(RegExp(r'\.0$'), '').replaceAll('.', ',')}jt',
  ];
  return words.any(has);
}

/// Catatan jurnal yang menyebut [t].
List<JournalEntry> entriesForTx(Iterable<JournalEntry> entries, MoneyTx t) => [
  for (final e in entries)
    if (entryMentionsTx(e, t)) e,
];

/// Transaksi yang disebut catatan [e].
List<MoneyTx> txForEntry(Iterable<MoneyTx> txs, JournalEntry e) => [
  for (final t in txs)
    if (entryMentionsTx(e, t)) t,
];
