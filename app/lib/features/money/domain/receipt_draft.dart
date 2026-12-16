import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import 'money_snapshot.dart';
import 'receipt_parser.dart';
import 'receipt_wallet.dart';
import 'tx_suggestions.dart';
import 'tx_text_parser.dart';

/// Isi transaksi (selalu pengeluaran) dari struk yang dibaca.
typedef ReceiptDraft = ({
  int amount,
  String note,
  String? categoryId,

  /// Null kalau dompetnya belum pasti.
  String? walletId,

  /// Aplikasi pembayar di struk yang belum punya dompet.
  String? payApp,
  DateTime occurredAt,
});

/// Tebak isi transaksi dari [scan]. [walletId] = dompet pilihan user, dipakai
/// kalau struk tidak menyebut dompet.
ReceiptDraft receiptDraft(
  ReceiptScan scan,
  MoneySnapshot snap, {
  required DateTime now,
  String? walletId,
}) {
  final note = scan.merchant ?? '';
  final amount = scan.total ?? 0;
  final day = scan.when;
  final payer = receiptPayer(scan, snap, preferred: walletId);
  return (
    amount: amount,
    note: note,
    categoryId: _category(scan, note, amount, snap),
    walletId: payer.walletId,
    payApp: payer.payApp,
    occurredAt:
        day == null || (!scan.hasTime && toLocalDate(day) == toLocalDate(now))
        ? now
        : scan.hasTime
        ? day
        : DateTime(day.year, day.month, day.day, 12),
  );
}

/// Urutan tebakan: pilihan user dulu untuk toko yang sama, jenis toko, lalu
/// barangnya.
String? _category(
  ReceiptScan scan,
  String note,
  int amount,
  MoneySnapshot snap,
) {
  final store = note.toLowerCase();
  for (final t in snap.transactions) {
    final c = snap.categoryById[t.categoryId];
    if (store.isNotEmpty &&
        t.type == 'expense' &&
        t.note?.toLowerCase() == store &&
        c != null &&
        !c.isArchived &&
        // "Lainnya" biasanya tebakan yang gagal, bukan pilihan.
        c.systemKey != 'other') {
      return c.id;
    }
  }
  for (final MapEntry(:key, value: re) in _stores.entries) {
    if (!re.hasMatch(store)) continue;
    for (final c in snap.categories) {
      if (c.systemKey == key && !c.isArchived) return c.id;
    }
  }
  return guessCategoryId(
    ParsedTx(
      key: '',
      note: note,
      amount: amount,
      type: 'expense',
      before: scan.items.replaceAll(',', ' '),
      after: '',
    ),
    snap,
  );
}

/// Jenis toko dari namanya (huruf kecil). Tagihan dan hiburan lebih dulu
/// karena nama produknya khas.
final _stores = {
  'bills': RegExp(
    r'\b(?:pln|pdam|telkomsel|indihome|telkom|indosat|im3|smartfren|axis|xl|'
    r'by\.?u|biznet|first ?media|myrepublic|bpjs|token listrik|pulsa|'
    r'paket data)\b',
  ),
  'entertainment': RegExp(
    r'\b(?:netflix|spotify|youtube|disney|vidio|viu|steam|cgv|xxi|cinepolis|'
    r'google play|playstation|garena|codashop|unipin|timezone|karaoke)\b',
  ),
  'food': RegExp(
    r'\b(?:kopi|coffee|cafe|café|kafe|kedai|resto|restoran|restaurant|rm|'
    r'rumah makan|warung|warteg|warkop|dapur|kantin|catering|bakery|roti|'
    r'donut|donat|pizza|burger|sushi|ramen|bakmi|bakso|mie|nasi|sate|soto|'
    r'ayam|bebek|geprek|seafood|martabak|dimsum|boba|es teh|teh|tea|mixue|'
    r'chatime|kfc|mcd|mcdonald\W?s?|hokben|solaria|starbucks|richeese|'
    r'go-?food|grab ?food|shopee ?food)\b',
  ),
  'transport': RegExp(
    r'\b(?:gojek|go-?ride|go-?car|grab\w*|maxim|indrive|blue ?bird|taksi|taxi|'
    r'pertamina|spbu|shell|parkir|parking|tol|e-?toll|kai|krl|commuter|mrt|'
    r'lrt|trans ?jakarta|damri|bengkel)\b',
  ),
  'shopping': RegExp(
    r'mart\b|\balfamidi\b|\b(?:super|mini)market\b|\b(?:swalayan|indomaret|'
    r'indogrosir|super ?indo|carrefour|tokopedia|shopee|lazada|blibli|'
    r'tik ?tok shop|uniqlo|miniso|watsons|guardian|gramedia|ikea|mr\.? ?diy|'
    r'ace hardware)\b',
  ),
};

/// Transaksi yang kemungkinan besar berasal dari struk yang sama: nominal
/// dan jamnya sama, atau (struk tanpa jam) nominal, toko, dan harinya sama.
MoneyTx? receiptDuplicate(
  ReceiptScan scan,
  ReceiptDraft draft,
  MoneySnapshot snap,
) {
  final note = draft.note.toLowerCase();
  for (final t in snap.transactions) {
    if (t.type != 'expense' || t.amount != draft.amount) continue;
    final same = scan.hasTime
        ? t.occurredAt.difference(draft.occurredAt).abs() <
              const Duration(minutes: 1)
        : t.localDate == toLocalDate(draft.occurredAt) &&
              (t.note ?? '').toLowerCase() == note;
    if (same) return t;
  }
  return null;
}
