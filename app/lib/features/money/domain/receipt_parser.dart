/// Membaca total, toko, dan waktu dari teks struk hasil OCR: struk kasir
/// (foto) maupun bukti bayar aplikasi (screenshot). Dart murni.
library;

import 'dart:math' as math;

/// Satu baris teks OCR beserta letaknya di gambar (piksel).
class ReceiptLine {
  const ReceiptLine(
    this.text, {
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    this.angle = 0,
  });

  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  /// Kemiringan teks dalam derajat; negatif = naik ke kanan.
  final double angle;

  double get _height => bottom - top;
}

/// Calon total. [label] = tulisan di struk; null = hasil hitungan app.
class ReceiptTotal {
  const ReceiptTotal(this.amount, this.label, [this.lines = const []]);

  final int amount;
  final String? label;

  /// Baris teks asalnya, untuk ditandai di foto.
  final List<ReceiptLine> lines;
}

class ReceiptScan {
  const ReceiptScan({
    this.choices = const [],
    this.sure = false,
    this.merchant,
    this.when,
    this.hasTime = false,
    this.method = '',
    this.items = '',
    this.text = '',
  });

  /// Calon total yang nominalnya berbeda, tebakan terbaik lebih dulu.
  final List<ReceiptTotal> choices;

  /// Total jelas: boleh langsung dicatat tanpa bertanya.
  final bool sure;
  final String? merchant;

  /// Waktu di struk; jam 00.00 kalau [hasTime] false.
  final DateTime? when;
  final bool hasTime;

  /// Teks huruf kecil untuk menebak dompet ([method]: cara bayar dan rekening
  /// asal, lalu [text]: semua kecuali penerima) dan kategori ([items]: baris
  /// barang saja).
  final String method;
  final String items;
  final String text;

  int? get total => choices.isEmpty ? null : choices.first.amount;
}

ReceiptScan parseReceipt(List<ReceiptLine> lines, {required DateTime now}) {
  final rows = _rows(lines);
  final totals = <ReceiptTotal>[];
  final grandTotals = <ReceiptTotal>[];
  final nominals = <ReceiptTotal>[];
  final method = <String>[];
  final items = <String>[];
  int? cash;
  int? change;
  var fee = 0;
  final others = <String>[];
  // Bagian "Dari …" atau "Ke …" berlaku untuk beberapa baris di bawahnya.
  _Side? side;
  var sideLeft = 0;

  for (final (i, row) in rows.indexed) {
    final prev = i > 0 ? rows[i - 1] : null;
    final next = i + 1 < rows.length ? rows[i + 1] : null;
    final low = row.low;

    if (_sourceRe.hasMatch(low)) {
      (side, sideLeft) = (_Side.source, 4);
    } else if (_receiverRe.hasMatch(low)) {
      (side, sideLeft) = (_Side.receiver, 4);
    } else if (sideLeft == 0 || _otherFieldRe.hasMatch(low)) {
      side = null;
    }
    if (sideLeft > 0) sideLeft--;
    if (side != _Side.receiver) others.add(low);

    if (side == _Side.source) {
      method.add(low);
    } else if (side == null && _methodRe.hasMatch(low)) {
      method.add(low);
      if (next != null &&
          !low.contains(RegExp(r'\s')) &&
          !_receiverRe.hasMatch(next.low)) {
        method.add(next.low);
      }
    }
    if (_totalRe.hasMatch(low)) {
      if (_notTotalRe.hasMatch(low)) continue;
      final t = _labelled(row, next);
      if (t != null) (_grandRe.hasMatch(low) ? grandTotals : totals).add(t);
      // Label sendirian di antara dua nominal: tidak jelas yang mana.
      if (row.amounts.isEmpty &&
          prev != null &&
          prev.label.isEmpty &&
          prev.amounts.isNotEmpty) {
        totals.add(ReceiptTotal(prev.amounts.last, null, prev.parts));
      }
    } else if (_changeRe.hasMatch(low)) {
      change ??= row.amounts.lastOrNull;
    } else if (_cashRe.hasMatch(low)) {
      cash ??= row.amounts.lastOrNull;
    } else if (_feeRe.hasMatch(low)) {
      fee += row.amounts.lastOrNull ?? 0;
    } else if (_nominalRe.hasMatch(low)) {
      final t = _labelled(row, next);
      if (t != null) nominals.add(t);
    } else {
      items.add(low);
    }
  }

  final text = rows.map((r) => r.low).join('\n');
  final blocked = _unpaidRe.hasMatch(text) || _incomingRe.hasMatch(text);
  var choices = _distinct([...grandTotals, ...totals]);
  var sure = choices.length == 1;
  var confirmed = false;

  if (choices.isEmpty && nominals.isNotEmpty) {
    choices = _distinct([
      if (fee > 0) ReceiptTotal(nominals.first.amount + fee, null),
      ...nominals,
    ]);
    sure = choices.length == 1;
  }
  if (choices.isEmpty) {
    // Tanpa kata "total": bukti bayar biasanya hanya memuat satu nominal.
    final rp = _distinct([
      for (final r in rows)
        if (r.hasRp && r.amounts.isNotEmpty) r.total(r.amounts.last),
    ]);
    if (rp.length == 1) {
      choices = rp;
      sure = _paidRe.hasMatch(text);
    } else {
      choices = _distinct(
        [
          for (final r in rows)
            if (!_cashRe.hasMatch(r.low) && !_changeRe.hasMatch(r.low))
              for (final a in r.hasRp ? r.amounts : r.grouped) r.total(a),
        ]..sort((a, b) => b.amount.compareTo(a.amount)),
      );
      sure = false;
    }
  } else if (cash != null && change != null && cash > change) {
    // Uang tunai dikurangi kembalian harus sama dengan total.
    final paid = cash - change;
    final i = choices.indexWhere((t) => t.amount == paid);
    if (i < 0) {
      choices = [choices.first, ReceiptTotal(paid, null), ...choices.skip(1)];
    } else {
      choices.insert(0, choices.removeAt(i));
    }
    sure = confirmed = i >= 0;
  }

  // Nominal seperti 117.080 sering kali 117.000 yang salah baca.
  if (!confirmed && choices.isNotEmpty && choices.first.amount % 50 != 0) {
    sure = false;
  }

  final (at, hasTime) = _when(rows, now);
  return ReceiptScan(
    choices: choices.take(3).toList(),
    sure: sure && !blocked,
    merchant: _merchant(rows),
    when: at,
    hasTime: hasTime,
    method: method.join('\n'),
    items: items.join('\n'),
    text: others.join('\n'),
  );
}

// --- Baris ---

class _Row {
  _Row(this.parts)
    : raw = (parts..sort((a, b) => a.left.compareTo(b.left)))
          .map((p) => p.text.trim())
          .join(' ')
          .replaceAll(RegExp(r'\s+'), ' ') {
    final clean = raw
        .replaceAll(_rpRe, ' ')
        // "117. 000" → "117.000"
        .replaceAllMapped(
          RegExp(r'(\d[.,])\s(?=[\dOo]{3}(?![\dA-Za-z]))'),
          (m) => m[1]!,
        );
    hasRp = _rpRe.hasMatch(raw);
    grouped = [for (final m in _groupedRe.allMatches(clean)) ?_digits(m[1]!)];
    amounts = [
      for (final m in _amountRe.allMatches(clean)) ?_digits(m[1] ?? m[2]!),
    ];
    label = clean
        .replaceAll(_amountRe, ' ')
        .replaceAll(RegExp(r'[:=.\-\s]+$|^[:=.\-\s]+'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  final List<ReceiptLine> parts;
  final String raw;
  late final String low = raw.toLowerCase();
  late final bool hasRp;

  /// Nominal yang ditulis dengan pemisah ribuan ("117.000").
  late final List<int> grouped;

  /// Semua nominal, termasuk "25000".
  late final List<int> amounts;

  /// Tulisan selain nominal.
  late final String label;

  ReceiptTotal total(int amount) =>
      ReceiptTotal(amount, label.isEmpty ? null : _sentence(label), parts);
}

/// Gabungkan teks yang sejajar (label di kiri, nominal di kanan). Foto yang
/// miring sedikit saja sudah menggeser kolom kanan ke baris tetangganya, jadi
/// posisi dihitung setelah diluruskan menurut kemiringan teksnya.
List<_Row> _rows(List<ReceiptLine> lines) {
  final tilt = _tilt(lines) * math.pi / 180;
  double y(ReceiptLine l) =>
      (l.top + l.bottom) / 2 * math.cos(tilt) -
      (l.left + l.right) / 2 * math.sin(tilt);
  final sorted = [
    for (final l in lines)
      if (l.text.trim().isNotEmpty) l,
  ]..sort((a, b) => y(a).compareTo(y(b)));
  final groups = <List<ReceiptLine>>[];
  for (final l in sorted) {
    final last = groups.lastOrNull?.first;
    if (last != null &&
        y(l) - y(last) < 0.5 * math.min(l._height, last._height)) {
      groups.last.add(l);
    } else {
      groups.add([l]);
    }
  }
  return [for (final g in groups) _Row(g)];
}

/// Kemiringan foto: nilai tengah, dengan teks panjang (lebih teliti) dihitung
/// lebih berat.
double _tilt(List<ReceiptLine> lines) {
  final sorted = [...lines]..sort((a, b) => a.angle.compareTo(b.angle));
  final total = sorted.fold(0.0, (sum, l) => sum + l.right - l.left);
  var seen = 0.0;
  for (final l in sorted) {
    seen += l.right - l.left;
    if (seen >= total / 2) return l.angle;
  }
  return 0;
}

/// Nominal di baris label, atau di baris bawahnya kalau label berdiri sendiri.
ReceiptTotal? _labelled(_Row row, _Row? next) {
  if (row.amounts.isNotEmpty) return row.total(row.amounts.last);
  if (next == null ||
      next.amounts.isEmpty ||
      row.raw.contains(RegExp(r'\d{2}|\s\d')) ||
      next.label.contains(RegExp('[A-Za-z]{2}'))) {
    return null;
  }
  return ReceiptTotal(next.amounts.last, _sentence(row.label), [
    ...row.parts,
    ...next.parts,
  ]);
}

List<ReceiptTotal> _distinct(List<ReceiptTotal> totals) {
  final seen = <int>{};
  return [
    for (final t in totals)
      if (seen.add(t.amount)) t,
  ];
}

// --- Nominal ---

final _rpRe = RegExp(r'(?<![A-Za-z])(?:rp|idr)\.?\s*', caseSensitive: false);

const _groupedPart = r'([\dOolI]{1,3}(?:[.,][\dOolI]{3})+)(?:[.,]\d{2})?';
const _before = r'(?<![A-Za-z\d.,])';
const _after = r'(?![\dA-Za-z]|[.,]\d)';
final _groupedRe = RegExp('$_before$_groupedPart$_after');
final _amountRe = RegExp(
  '$_before(?:$_groupedPart|'
  r'(?<![:/-])(\d{3,9})(?:[.,]\d{2})?(?![:/-]))'
  '$_after',
);

/// Angka Rupiah; huruf yang mirip angka (O, l, I) ikut dibetulkan. Null kalau
/// bukan nominal yang masuk akal.
int? _digits(String s) {
  if (!s.contains(RegExp(r'\d')) || s.startsWith('0')) return null;
  final n = int.tryParse(
    s
        .replaceAll(RegExp('[Oo]'), '0')
        .replaceAll(RegExp('[lI]'), '1')
        .replaceAll(RegExp('[.,]'), ''),
  );
  return n == null || n < 100 || n > 999999999 ? null : n;
}

// --- Kata kunci (teks huruf kecil) ---

final _totalRe = RegExp(r't[o0]ta[l1i]');
final _grandRe = RegExp(
  r'grand|bayar|akhir|tagihan|transaksi|amount|\bdue\b|\bpaid\b',
);
final _notTotalRe = RegExp(
  r'sub\s*-?\s*t[o0]ta|\b(?:diskon|disc|discount|hemat|potongan|promo|pajak|'
  r'ppn|pb1|tax|poin|points?|saldo|voucher|cashback)\b',
);
final _cashRe = RegExp(r'\b(?:tunai|cash|uang)\b');
final _changeRe = RegExp(r'\b(?:kembali|kembalian|change)\b');
final _feeRe = RegExp(r'\b(?:biaya|admin|ongkir|ongkos|fee)\b');
final _nominalRe = RegExp(r'\b(?:nominal|jumlah|amount)\b');
final _methodRe = RegExp(
  r'\b(?:metode|sumber|dari rekening|bayar dengan|pembayaran via|debit|'
  r'kredit|qris|tunai|cash)\b',
);

enum _Side { source, receiver }

final _sourceRe = RegExp(
  r'^(?:dari|from|sumber|metode|payment method|pengirim|penerbit|issuer|'
  r'(?:di)?bayar (?:dengan|pakai|via)|pembayaran via|'
  r'(?:nama |bank |no\.? |nomor )?(?:rekening )?(?:sumber|asal|pengirim))\b',
);
final _receiverRe = RegExp(
  r'^(?:ke|to|kepada|tujuan|penerima|merchant|acquirer|pengakuisisi|'
  r'(?:di)?bayar ke|pembayaran ke|transfer ke|'
  r'(?:nama |bank |no\.? |nomor )?(?:rekening )?(?:tujuan|penerima|merchant))\b',
);
final _otherFieldRe = RegExp(
  r'^(?:tanggal|tgl|waktu|jam|total|nominal|jumlah|biaya|admin|no|nomor|id|'
  r'status|catatan|keterangan|berita|tipe|jenis|rrn|ref\w*|detail|rincian|'
  r'kategori)\b',
);
final _paidRe = RegExp(
  r'\b(?:berhasil|sukses|success|successful|lunas|paid)\b',
);
final _unpaidRe = RegExp(
  r'\b(?:gagal|dibatalkan|menunggu|pending|belum (?:di)?bayar|kedaluwarsa|'
  r'kadaluarsa|expired|failed)\b',
);
final _incomingRe = RegExp(
  r'\b(?:(?:transfer|uang|dana) masuk|diterima dari|refund|'
  r'pengembalian dana|top ?up|isi saldo)\b',
);

// --- Toko ---

final _merchantLabelRe = RegExp(
  r'^(?:(?:nama )?(?:merchant|penerima)|nama toko|dibayar ke|bayar ke|'
  r'pembayaran ke|transfer ke|kepada|tujuan|ke|to)\b\s*:?\s*',
  caseSensitive: false,
);
final _notMerchantRe = RegExp(
  r'\b(?:struk|nota|receipt|invoice|kwitansi|bukti|pembayaran|transaksi|'
  r'transfer|berhasil|sukses|success|selamat|welcome|npwp|telp|telepon|phone|'
  r'jl|jln|jalan|www|https?|kasir|cashier|tanggal|tgl|waktu|metode|detail|'
  r'rincian|pelanggan|customer|order|pesanan|no|alamat|status|gagal|menunggu|'
  r'gopay|ovo|dana|shopeepay|linkaja|qris|\w*bank|bca|bri|brimo|bni|'
  r'mandiri|livin|jago|jenius|blu|bsi|mobile)\b|@|\.com|\.id',
);

String? _merchant(List<_Row> rows) {
  for (final (i, row) in rows.indexed) {
    final m = _merchantLabelRe.firstMatch(row.raw);
    if (m == null) continue;
    final rest = row.raw.substring(m.end);
    final name = rest.isNotEmpty || i + 1 == rows.length
        ? rest
        : rows[i + 1].raw;
    if (_looksLikeName(name)) return _tidyName(name);
  }
  for (final row in rows) {
    if (_totalRe.hasMatch(row.low)) break;
    if (row.amounts.isEmpty &&
        !_notMerchantRe.hasMatch(row.low) &&
        _date(row.low) == null &&
        _looksLikeName(row.raw)) {
      return _tidyName(row.raw);
    }
  }
  return null;
}

bool _looksLikeName(String s) =>
    RegExp('[A-Za-z]{3}').hasMatch(s) &&
    RegExp('[A-Za-z]').allMatches(s).length >= s.length * 0.6;

/// "TOKO SEGAR JAYA" → "Toko Segar Jaya"; penulisan campuran dibiarkan.
String _tidyName(String s) {
  final name = s.trim();
  final cut = name.length > 60 ? name.substring(0, 60).trim() : name;
  if (cut != cut.toUpperCase()) return cut;
  return cut
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0] + w.substring(1).toLowerCase())
      .join(' ');
}

String _sentence(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

// --- Tanggal dan jam ---

const _months = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'mei': 5, 'may': 5, 'jun': 6, //
  'jul': 7, 'agu': 8, 'ags': 8, 'aug': 8, 'sep': 9, 'okt': 10, 'oct': 10,
  'nov': 11, 'des': 12, 'dec': 12,
};
final _ymdRe = RegExp(r'(?<!\d)(20\d\d)[-/.](\d{1,2})[-/.](\d{1,2})(?!\d)');
final _dmyRe = RegExp(
  r'(?<!\d)(\d{1,2})[-/.](\d{1,2})[-/.](20\d\d|\d\d)(?!\d)',
);
final _dMonYRe = RegExp(
  r'(?<!\d)(\d{1,2})[\s-]*([a-z]{3,9})\.?[\s,-]*(20\d\d|\d\d)(?!\d)',
);
final _monDYRe = RegExp(r'([a-z]{3,9})\.?\s+(\d{1,2}),?\s+(20\d\d)(?!\d)');
final _timeRe = RegExp(
  r'(?<![\d.,:])([01]?\d|2[0-3])[:.]([0-5]\d)(?:[:.][0-5]\d)?(?![\d:])'
  r'\s*([ap]m)?',
);
final _timeLabelRe = RegExp(r'\b(?:jam|waktu|pukul|time|wib|wita|wit)\b');

/// Tanggal sah di [low] beserta sisa teksnya (untuk mencari jam).
(DateTime, String)? _date(String text) {
  // "16/12/ 2026" → "16/12/2026"
  final low = text.replaceAllMapped(RegExp(r'(\d[-/])\s(?=\d)'), (m) => m[1]!);
  for (final (re, pick) in [
    (_ymdRe, (Match m) => (m[1]!, m[2]!, m[3]!)),
    (_dmyRe, (Match m) => (m[3]!, m[2]!, m[1]!)),
    (_dMonYRe, (Match m) => (m[3]!, m[2]!, m[1]!)),
    (_monDYRe, (Match m) => (m[3]!, m[1]!, m[2]!)),
  ]) {
    for (final m in re.allMatches(low)) {
      final (y, mo, d) = pick(m);
      var month = int.tryParse(mo) ?? _months[mo.substring(0, 3)] ?? 0;
      var day = int.parse(d);
      // Format Amerika: 10/21/2026.
      if (month > 12 && day <= 12) (month, day) = (day, month);
      final year = int.parse(y) + (y.length == 2 ? 2000 : 0);
      final date = DateTime(year, month, day);
      if (month < 1 || date.month != month || date.day != day) continue;
      return (date, low.replaceRange(m.start, m.end, ' '));
    }
  }
  return null;
}

(DateTime?, bool) _when(List<_Row> rows, DateTime now) {
  for (final (i, row) in rows.indexed) {
    final found = _date(row.low);
    if (found == null) continue;
    final (date, rest) = found;
    if (date.isAfter(now.add(const Duration(days: 1))) ||
        date.isBefore(DateTime(now.year - 2, now.month, now.day))) {
      continue;
    }
    // Jam di baris yang sama, lalu di baris sebelah atau yang berlabel jam.
    // Jam lain diabaikan: di screenshot itu bisa jam HP.
    for (final s in [
      rest,
      if (i + 1 < rows.length) rows[i + 1].low,
      for (final r in rows)
        if (_timeLabelRe.hasMatch(r.low)) r.low,
    ]) {
      final m = _timeRe.firstMatch(s);
      if (m == null) continue;
      var hour = int.parse(m[1]!);
      if (m[3] == 'pm' && hour < 12) hour += 12;
      if (m[3] == 'am' && hour == 12) hour = 0;
      return (
        DateTime(date.year, date.month, date.day, hour, int.parse(m[2]!)),
        true,
      );
    }
    return (date, false);
  }
  return (null, false);
}
