import '../../../core/database/app_database.dart';
import 'money_snapshot.dart';
import 'tx_suggestions.dart';
import 'tx_text_parser.dart';
import 'wallet_cover.dart';

export 'money_calendar.dart' show shortAmount;

/// Satu baris "Catat cepat" yang terbaca: "kopi 28 gopay".
class QuickLine {
  const QuickLine({
    required this.key,
    required this.note,
    required this.amount,
    required this.type,
    required this.walletId,
    this.toWalletId,
    this.categoryId,
    this.categorySure = false,
  });

  /// Nomor baris + teksnya: pilihan yang diubah user tetap menempel di baris
  /// itu selama teksnya tidak diganti.
  final String key;
  final String note;
  final int amount;

  /// expense | income | transfer
  final String type;
  final String walletId;
  final String? toWalletId;
  final String? categoryId;

  /// Kategori ditebak dari kata kunci atau catatan lama; false = "Lainnya"
  /// sementara, user diminta memilih.
  final bool categorySure;

  bool get isTransfer => type == 'transfer';

  /// Transfer butuh dompet tujuan yang berbeda.
  bool get isComplete =>
      !isTransfer || (toWalletId != null && toWalletId != walletId);

  QuickLine copyWith({
    String? note,
    int? amount,
    String? type,
    String? walletId,
    String? toWalletId,
    String? categoryId,
    bool? categorySure,
  }) => QuickLine(
    key: key,
    note: note ?? this.note,
    amount: amount ?? this.amount,
    type: type ?? this.type,
    walletId: walletId ?? this.walletId,
    toWalletId: toWalletId ?? this.toWalletId,
    categoryId: categoryId ?? this.categoryId,
    categorySure: categorySure ?? this.categorySure,
  );
}

/// Nominal di akhir kata: 28, 28rb, 28k, 28.000, 1,5jt, 8jt.
final _amountRe = RegExp(
  r'(?<![\p{L}\p{N}])(\d{1,3}(?:\.\d{3})+|\d+(?:[.,]\d+)?)\s?(rb|ribu|k|jt|juta)?(?![\p{L}\p{N}])',
  unicode: true,
  caseSensitive: false,
);

final _incomeRe = RegExp(
  r'(^\+)|\b(gaji|gajian|bonus|thr|terima|diterima|dapat|refund|cashback|jual|untung|masuk)\b',
  caseSensitive: false,
);

final _toRe = RegExp(r'\b(ke|to)\b', caseSensitive: false);

/// Angka polos di bawah 1.000 dianggap ribuan ("28" = Rp28.000): user
/// jarang mencatat di bawah seribu rupiah.
int? quickAmount(String number, String? unit) {
  final u = unit?.toLowerCase();
  final grouped = RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(number);
  final n = grouped
      ? double.tryParse(number.replaceAll('.', ''))
      : double.tryParse(number.replaceAll(',', '.'));
  if (n == null || n <= 0) return null;
  final value = switch (u) {
    'rb' || 'ribu' || 'k' => n * 1000,
    'jt' || 'juta' => n * 1000000,
    _ => grouped || n >= 1000 ? n : n * 1000,
  };
  final rounded = value.round();
  return rounded > 0 && rounded < 100000000000 ? rounded : null;
}

/// Kata yang menyebut dompet: nama dompetnya, nama template kartunya
/// (gopay, bca), atau jenisnya (tunai, bank).
List<({int start, int end, String walletId})> _walletMentions(
  String text,
  MoneySnapshot snap,
) {
  final lower = text.toLowerCase();
  final found = <({int start, int end, String walletId})>[];
  bool taken(int s, int e) => found.any((f) => s < f.end && e > f.start);
  void scan(String word, String walletId) {
    final w = word.trim().toLowerCase();
    if (w.length < 2) return;
    final re = RegExp(
      '(?<![\\p{L}\\p{N}])${RegExp.escape(w)}(?![\\p{L}\\p{N}])',
      unicode: true,
    );
    for (final m in re.allMatches(lower)) {
      if (!taken(m.start, m.end)) {
        found.add((start: m.start, end: m.end, walletId: walletId));
      }
    }
  }

  // Nama lengkap dulu (paling spesifik), lalu nama template, lalu jenis.
  final byLength = [...snap.wallets]
    ..sort((a, b) => b.name.length.compareTo(a.name.length));
  for (final w in byLength) {
    scan(w.name, w.id);
  }
  for (final w in snap.wallets) {
    final cover = WalletCover.parse(w.color, w.type);
    if (cover.kind == CoverKind.template) {
      scan(cover.key, w.id);
      scan(WalletCover.templates[cover.key]!.label, w.id);
    }
  }
  Wallet? firstOf(String type) =>
      snap.wallets.where((w) => w.type == type).firstOrNull;
  for (final (words, type) in [
    (const ['tunai', 'cash', 'kes'], 'cash'),
    (const ['bank', 'rekening', 'rek', 'atm', 'debit', 'tf'], 'bank'),
    (
      const [
        'ewallet',
        'e-wallet',
        'gopay',
        'ovo',
        'dana',
        'shopeepay',
        'spay',
        'linkaja',
        'qris',
      ],
      'ewallet',
    ),
  ]) {
    final w = firstOf(type);
    if (w == null) continue;
    for (final word in words) {
      scan(word, w.id);
    }
  }
  found.sort((a, b) => a.start.compareTo(b.start));
  return found;
}

/// Membaca teks "Catat cepat" baris per baris. [mode] = segmen yang dipilih
/// (expense | income | transfer); kata seperti "gaji" membuat baris jadi
/// pemasukan, dan baris "… dari A ke B" dengan dua dompet jadi transfer.
List<QuickLine> parseQuickLines(
  String text,
  MoneySnapshot snap, {
  String mode = 'expense',
}) {
  if (snap.wallets.isEmpty) return const [];
  final out = <QuickLine>[];
  final lines = text.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;
    final amounts = _amountRe.allMatches(line).toList();
    if (amounts.isEmpty) continue;
    // Angka terakhir = nominal ("beli 2 kopi 30" → 30rb).
    final m = amounts.last;
    final amount = quickAmount(m.group(1)!, m.group(2));
    if (amount == null) continue;

    final mentions = _walletMentions(line, snap);
    final walletIds = <String>[];
    for (final w in mentions) {
      if (!walletIds.contains(w.walletId)) walletIds.add(w.walletId);
    }
    final hasTo = _toRe.hasMatch(line);
    // Mode Pindah dengan satu dompet: dompet tujuan belum disebut.
    final isTransfer =
        mode == 'transfer' || (walletIds.length >= 2 && hasTo);
    final type = isTransfer
        ? 'transfer'
        : (mode == 'income' || _incomeRe.hasMatch(line) ? 'income' : 'expense');

    // Catatan = teks tanpa nominal, nama dompet, dan kata sambung.
    final cut = <(int, int)>[
      (m.start, m.end),
      for (final w in mentions) (w.start, w.end),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    var note = line;
    for (final (s, e) in cut) {
      note = note.substring(0, s) + note.substring(e);
    }
    note = note
        .replaceAll(RegExp(r'^\+'), '')
        .replaceAll(
          RegExp(r'\b(ke|to|dari|pakai|pake|via|di)\b', caseSensitive: false),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (note.isNotEmpty) note = note[0].toUpperCase() + note.substring(1);

    final key = '$i:$line';
    if (isTransfer) {
      out.add(
        QuickLine(
          key: key,
          note: note,
          amount: amount,
          type: type,
          walletId: walletIds.isEmpty ? snap.wallets.first.id : walletIds[0],
          toWalletId: walletIds.length >= 2 ? walletIds[1] : null,
          categorySure: true,
        ),
      );
      continue;
    }
    final parsed = ParsedTx(
      key: key,
      note: note,
      amount: amount,
      type: type,
      before: line.substring(0, m.start),
      after: line.substring(m.end),
    );
    final sure = matchCategoryId(parsed, snap);
    out.add(
      QuickLine(
        key: key,
        note: note,
        amount: amount,
        type: type,
        walletId: walletIds.isEmpty ? snap.wallets.first.id : walletIds.first,
        categoryId: sure ?? fallbackCategoryId(type, snap),
        categorySure: sure != null,
      ),
    );
  }
  return out;
}

/// Saran chip di Beranda: catatan + nominal yang paling sering dicatat
/// 60 hari terakhir ("Kopi 28rb").
List<({String note, int amount})> frequentExpenses(
  MoneySnapshot snap,
  DateTime now, {
  int limit = 3,
}) {
  final since = now.subtract(const Duration(days: 60));
  final counts = <String, ({String note, int amount, int n})>{};
  for (final t in snap.transactions) {
    if (t.type != 'expense' || t.occurredAt.isBefore(since)) continue;
    final note = t.note?.trim() ?? '';
    if (note.isEmpty || note.length > 24) continue;
    final k = '${note.toLowerCase()}|${t.amount}';
    final prev = counts[k];
    counts[k] = (note: note, amount: t.amount, n: (prev?.n ?? 0) + 1);
  }
  final list = counts.values.where((e) => e.n >= 2).toList()
    ..sort((a, b) => b.n.compareTo(a.n));
  final seen = <String>{};
  final out = <({String note, int amount})>[];
  for (final e in list) {
    if (!seen.add(e.note.toLowerCase())) continue;
    out.add((note: e.note, amount: e.amount));
    if (out.length == limit) break;
  }
  return out;
}

