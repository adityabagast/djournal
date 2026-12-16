// Struk di sini semuanya karangan, bukan struk asli.
import 'package:djournal/features/money/domain/receipt_parser.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 10, 22, 9);

/// Tiap entri = satu baris struk; `|` memisahkan kolom kiri dan kanan, yang
/// oleh OCR dibaca sebagai dua baris teks terpisah.
List<ReceiptLine> _lines(List<String> rows, {double tilt = 0}) => [
  for (final (i, row) in rows.indexed)
    for (final (j, part) in row.split('|').indexed)
      ReceiptLine(
        part.trim(),
        left: j * 300,
        top: i * 40 + j * tilt,
        right: j * 300 + 200,
        bottom: i * 40 + 24 + j * tilt,
      ),
];

ReceiptScan _parse(List<String> rows, {double tilt = 0}) =>
    parseReceipt(_lines(rows, tilt: tilt), now: _now);

const _store = [
  'TOKO SEGAR JAYA',
  'Jl. Melati No. 12, Bandung',
  'Telp. 022-5550123',
  '21/10/2026 18:42:10',
  'BERAS 5 KG | 68.500',
  'TELUR 1 KG | 29.000',
  'MINYAK 1 L | 19.500',
  'TOTAL | 117.000',
  'TUNAI | 120.000',
  'KEMBALI | 3.000',
];

void main() {
  group('struk kasir', () {
    test('total diambil dari baris TOTAL, bukan uang tunai', () {
      final r = _parse(_store);
      expect(r.total, 117000);
      expect(r.sure, isTrue);
    });

    test('foto yang agak miring tetap terbaca', () {
      expect(_parse(_store, tilt: 9).total, 117000);
    });

    test('toko dan waktu terbaca', () {
      final r = _parse(_store);
      expect(r.merchant, 'Toko Segar Jaya');
      expect(r.when, DateTime(2026, 10, 21, 18, 42));
      expect(r.hasTime, isTrue);
    });

    test('subtotal, jumlah barang, diskon, dan pajak bukan total', () {
      final r = _parse([
        'WARUNG CONTOH',
        'Subtotal | 50.000',
        'Total item | 3',
        'Total diskon | 5.000',
        'PPN 11% | 4.950',
        'Total | 49.950',
      ]);
      expect(r.total, 49950);
      expect(r.sure, isTrue);
    });

    test('tulisan total yang sama dengan nominal sama tidak membingungkan', () {
      final r = _parse([
        'WARUNG CONTOH',
        'Total belanja | 45.000',
        'Total bayar | 45.000',
      ]);
      expect(r.total, 45000);
      expect(r.sure, isTrue);
    });

    test('tunai dikurangi kembalian memastikan total', () {
      final r = _parse([
        'WARUNG CONTOH',
        'Total | 50.000',
        'Total akhir | 45.000',
        'Tunai | 100.000',
        'Kembali | 55.000',
      ]);
      expect(r.total, 45000);
      expect(r.sure, isTrue);
    });

    test('total tidak cocok dengan tunai dan kembalian: tanya dulu', () {
      final r = _parse([
        'WARUNG CONTOH',
        'Total | 17.000',
        'Tunai | 120.000',
        'Kembali | 3.000',
      ]);
      expect(r.sure, isFalse);
      expect(r.choices.map((c) => c.amount), containsAll([17000, 117000]));
    });
  });

  group('cara menulis nominal', () {
    for (final (text, amount) in [
      ('Rp117.000', 117000),
      ('Rp 117.000,00', 117000),
      ('117,000', 117000),
      ('117,000.00', 117000),
      ('1.250.000', 1250000),
      ('25000', 25000),
      ('117. 000', 117000),
      ('l17.OOO', 117000),
      ('500', 500),
    ]) {
      test(text, () => expect(_parse(['Total | $text']).total, amount));
    }

    test('huruf TOTAL yang salah baca tetap dikenali', () {
      expect(_parse(['T0TAL | 9.500']).total, 9500);
    });
  });

  group('bukti bayar aplikasi', () {
    test('nominal besar tanpa tulisan total', () {
      final r = _parse([
        'Pembayaran berhasil',
        'Rp25.000',
        'Kopi Senja',
        '21 Okt 2026 · 08.15',
        'Metode | GoPay',
      ]);
      expect(r.total, 25000);
      expect(r.sure, isTrue);
      expect(r.merchant, 'Kopi Senja');
      expect(r.when, DateTime(2026, 10, 21, 8, 15));
      expect(r.method, contains('gopay'));
    });

    test('nilai di bawah labelnya', () {
      final r = _parse([
        'Transaksi Berhasil',
        'Merchant',
        'Kopi Senja',
        'Total Pembayaran',
        'Rp25.000',
      ]);
      expect(r.total, 25000);
      expect(r.merchant, 'Kopi Senja');
    });

    test('dua total berbeda: pilih total bayar tapi tanya dulu', () {
      final r = _parse([
        'Dapur Senja',
        'Total pesanan | 64.000',
        'Ongkos kirim | 8.000',
        'Total bayar | 72.000',
      ]);
      expect(r.total, 72000);
      expect(r.sure, isFalse);
      expect(r.choices.map((c) => c.amount), [72000, 64000]);
      expect(r.choices.first.label, 'Total bayar');
    });

    test('ada biaya admin tanpa total: tanya dulu', () {
      final r = _parse([
        'Transfer Berhasil',
        'Nominal | Rp100.000',
        'Biaya admin | Rp2.500',
      ]);
      expect(r.sure, isFalse);
      expect(r.choices.map((c) => c.amount), [102500, 100000]);
    });

    test('pembayaran gagal atau belum dibayar tidak langsung dicatat', () {
      for (final status in ['Pembayaran gagal', 'Menunggu pembayaran']) {
        final r = _parse([status, 'Total | Rp25.000']);
        expect(r.total, 25000);
        expect(r.sure, isFalse, reason: status);
      }
    });

    test('uang masuk tidak langsung dicatat sebagai pengeluaran', () {
      expect(_parse(['Transfer masuk', 'Total | Rp25.000']).sure, isFalse);
    });
  });

  group('tidak yakin atau tidak terbaca', () {
    test('tanpa nominal sama sekali', () {
      final r = _parse(['foto kucing', 'halo']);
      expect(r.total, isNull);
      expect(r.sure, isFalse);
    });

    test('kosong', () => expect(_parse([]).total, isNull));

    test('nominal tanpa kata total hanya jadi pilihan', () {
      final r = _parse(['WARUNG CONTOH', 'Nasi | 15.000', 'Teh | 5.000']);
      expect(r.sure, isFalse);
      expect(r.choices.first.amount, 15000);
    });

    test('nomor telepon, tanggal, dan nomor struk bukan nominal', () {
      final r = _parse([
        'WARUNG CONTOH',
        'Telp 081234567890',
        'No 000123456789',
        '21.10.2026',
      ]);
      expect(r.total, isNull);
    });
  });

  group('tanggal', () {
    for (final (text, date) in [
      ('21-10-26 18:42', DateTime(2026, 10, 21, 18, 42)),
      ('2026-10-21 18:42', DateTime(2026, 10, 21, 18, 42)),
      ('21 Oktober 2026 18.42 WIB', DateTime(2026, 10, 21, 18, 42)),
      ('Oct 21, 2026 06:42 PM', DateTime(2026, 10, 21, 18, 42)),
    ]) {
      test(text, () => expect(_parse([text, 'Total | 9.500']).when, date));
    }

    test('tanpa jam memakai tanggalnya saja', () {
      final r = _parse(['21/10/2026', 'Total | 9.500']);
      expect(r.when, DateTime(2026, 10, 21));
      expect(r.hasTime, isFalse);
    });

    test('tanggal mustahil atau di masa depan diabaikan', () {
      expect(_parse(['31/02/2026', 'Total | 9.500']).when, isNull);
      expect(_parse(['21/10/2031', 'Total | 9.500']).when, isNull);
    });
  });

  // Hasil OCR sungguhan dari struk karangan yang difoto miring ±1,2°.
  group('hasil OCR dari HP', () {
    List<ReceiptLine> ocr(String data) => [
      for (final row in data.trim().split('\n'))
        if (row.trim().split('|') case [
          final text,
          final left,
          final top,
          final right,
          final bottom,
          final angle,
        ])
          ReceiptLine(
            text,
            left: double.parse(left),
            top: double.parse(top),
            right: double.parse(right),
            bottom: double.parse(bottom),
            angle: double.parse(angle),
          ),
    ];
    final now = DateTime(2026, 12, 16, 23);
    const store = '''
BERAS 5 KG|200|565|435|602|-1.35
TELUR 1 KG|201|639|437|678|-1.88
TOTAL|204|841|318|873|-0.87
Jl. Melati No. 12, Contoh|413|280|1008|328|-1.20
MINYAK 1 L|201|716|439|750|-0.77
TUNAI|206|916|320|947|-0.69
KEMBALI|209|988|370|1022|-1.08
TOKO SEGAR JAYA|530|208|889|247|-1.18
16/12/ 2026 08:42:10 Kasir 02|397|424|1048|478|-1.23
Telp 022 -5550123|536|353|911|403|-1.54
Terima kasih|585|1091|868|1131|-1.44
68.50e|1094|549|1232|582|-1.18
29.000|1096|623|1234|658|-1.38
19.50e|1098|698|1234|733|-1.51
117.080|1076|824|1242|856|0.0
120.000|1078|896|1239|929|-0.89
3.000|1128|971|1241|1003|-0.62''';

    test('struk miring: total tidak tertukar dengan baris di bawahnya', () {
      final r = parseReceipt(
        ocr(store.replaceAll('117.080', '117.000')),
        now: now,
      );
      expect(r.total, 117000);
      expect(r.sure, isTrue);
      expect(r.merchant, 'Toko Segar Jaya');
      expect(r.when, DateTime(2026, 12, 16, 8, 42));
    });

    test('angka total salah baca: ditanyakan, bukan langsung dicatat', () {
      final r = parseReceipt(ocr(store), now: now);
      expect(r.sure, isFalse);
      expect(r.choices.map((c) => c.amount), [117080, 117000]);
    });

    test('dua total di struk miring', () {
      final r = parseReceipt(
        ocr('''
Total pesanan|202|616|512|652|0.0
Ongkos kirim|203|683|489|734|-2.11
Total bayar|205|765|466|804|0.0
DAPUR SENJA|581|209|843|245|-1.31
16/12/2026 12:05|524|282|902|325|-1.16
Barang tidak dapat ditukar|416|936|1039|991|-1.54
64.000|1098|599|1239|630|0.0
8.000|1124|672|1238|704|-0.86
72.000|1100|747|1241|780|-1.26'''),
        now: now,
      );
      expect(r.choices.map((c) => c.amount), [72000, 64000]);
    });
  });

  group('lebih baik bertanya daripada salah catat', () {
    test('total ganjil tanpa tunai dan kembalian', () {
      final r = _parse(['Total | 117.080']);
      expect(r.total, 117080);
      expect(r.sure, isFalse);
    });

    test('total ganjil yang cocok dengan tunai dan kembalian', () {
      expect(
        _parse(['Total | 17.080', 'Tunai | 20.080', 'Kembali | 3.000']).sure,
        isTrue,
      );
    });

    test('label total berdiri sendiri di antara dua nominal', () {
      final r = _parse(['117.000', 'TOTAL', '120.000']);
      expect(r.sure, isFalse);
      expect(r.choices.map((c) => c.amount), containsAll([117000, 120000]));
    });

    test('nama bank bukan nama toko', () {
      final r = _parse([
        'Bank Contoh',
        'BCA mobile',
        'Transaksi Berhasil',
        'Rp25.000',
        'Kopi Senja',
      ]);
      expect(r.merchant, 'Kopi Senja');
    });
  });
}
