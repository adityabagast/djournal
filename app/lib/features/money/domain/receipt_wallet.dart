import '../../../core/database/app_database.dart';
import 'money_snapshot.dart';
import 'receipt_parser.dart';

/// Dompet yang membayar struk. [walletId] null = belum pasti, harus ditanya;
/// [payApp] terisi kalau aplikasi pembayarnya dikenal tapi belum ada dompetnya.
typedef ReceiptPayer = ({String? walletId, String? payApp});

/// Cari pembayar di [scan]. [preferred] = dompet yang sudah dipilih user,
/// dipakai kalau struk tidak menyebut dompet.
ReceiptPayer receiptPayer(
  ReceiptScan scan,
  MoneySnapshot snap, {
  String? preferred,
}) {
  // Nama toko ("Ayam Jago") bukan aplikasi pembayar.
  final merchant = scan.merchant?.toLowerCase() ?? '';
  String clean(String s) => merchant.isEmpty ? s : s.replaceAll(merchant, ' ');
  final method = clean(scan.method);
  final text = clean(scan.text);

  final named = [
    for (final w in snap.wallets)
      if (w.type != 'cash' &&
          _brandOf(w.name) == null &&
          _mentions(method, w.name))
        w,
  ];
  if (named.length == 1) return (walletId: named.single.id, payApp: null);

  for (final (part, isMethod) in [(method, true), (text, false)]) {
    final brands = _brands.where((b) => b.re.hasMatch(part)).toList();
    if (brands.length == 1) {
      final brand = brands.single;
      final own = snap.wallets.where((w) => _brandOf(w.name) == brand).toList();
      return switch (own) {
        [final w] => (walletId: w.id, payApp: null),
        [] => (
          walletId: preferred,
          payApp: preferred == null ? brand.name : null,
        ),
        _ => (
          walletId: own.any((w) => w.id == preferred) ? preferred : null,
          payApp: null,
        ),
      };
    }
    if (brands.isNotEmpty) return (walletId: preferred, payApp: null);
    if (isMethod && _cashRe.hasMatch(part)) {
      final cash = snap.wallets.where((w) => w.type == 'cash');
      if (cash.length == 1) return (walletId: cash.single.id, payApp: null);
    }
  }

  if (preferred != null) return (walletId: preferred, payApp: null);
  final List<Wallet> fits = _digitalRe.hasMatch(scan.text)
      ? snap.wallets.where((w) => w.type != 'cash').toList()
      : snap.wallets;
  return (walletId: fits.length == 1 ? fits.single.id : null, payApp: null);
}

typedef _Brand = ({String name, RegExp re});

/// Bank dan e-wallet yang namanya bisa muncul di struk (teks huruf kecil).
final List<_Brand> _brands = [
  for (final (name, re) in [
    ('SeaBank', r'\bsea ?bank\b'),
    ('Bank Jago', r'\bjago\b'),
    ('ShopeePay', r'\bshopee ?pay\b'),
    ('GoPay', r'\bgo-?pay\b'),
    ('OVO', r'\bovo\b'),
    // "Sumber dana" dan "dana masuk" bukan nama aplikasi.
    ('DANA', r'(?<!\bsumber )\bdana\b(?! (?:masuk|darurat|kembali|tujuan))'),
    ('LinkAja', r'\blink ?aja\b'),
    ('BCA', r'\b(?:my)?bca\b'),
    ('blu', r'\bblu\b'),
    ('Mandiri', r'\bmandiri\b|\blivin\b'),
    ('BNI', r'\bbni\b|\bwondr\b'),
    ('BRI', r'\bbri\b|\bbrimo\b'),
    ('BSI', r'\bbsi\b|\bbyond\b'),
    ('BTN', r'\bbtn\b'),
    ('CIMB', r'\bcimb\b|\bocto\b'),
    ('Permata', r'\bpermata ?bank\b|\bbank permata\b|\bpermata\b'),
    ('Danamon', r'\bdanamon\b'),
    ('Jenius', r'\bjenius\b'),
    ('Neobank', r'\bneo ?bank\b|\bbank neo\b'),
    ('Allo Bank', r'\ballo ?bank\b'),
    ('Superbank', r'\bsuper ?bank\b'),
    ('Krom', r'\bkrom\b'),
    ('OCBC', r'\bocbc\b'),
    ('DBS', r'\bdbs\b|\bdigibank\b'),
  ])
    (name: name, re: RegExp(re)),
];

_Brand? _brandOf(String walletName) {
  final name = walletName.toLowerCase();
  return _brands.where((b) => b.re.hasMatch(name)).firstOrNull;
}

bool _mentions(String text, String name) {
  final n = name.trim().toLowerCase();
  return n.length > 2 &&
      RegExp(
        '(?<![\\p{L}\\p{N}])${RegExp.escape(n)}(?![\\p{L}\\p{N}])',
        unicode: true,
      ).hasMatch(text);
}

final _cashRe = RegExp(
  r'(?<!\bnon[ -]?)(?<!\b(?:tarik|setor|penarikan|setoran) )\b(?:tunai|cash)\b',
);
final _digitalRe = RegExp(
  r'\b(?:qris|debit|kredit|credit|transfer|rekening|non[ -]?tunai|cashless|'
  r'(?:pembayaran|transaksi) (?:berhasil|sukses))\b',
);
