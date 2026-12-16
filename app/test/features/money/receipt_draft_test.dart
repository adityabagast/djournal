import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/features/money/data/money_repository.dart';
import 'package:djournal/features/money/domain/money_snapshot.dart';
import 'package:djournal/features/money/domain/receipt_draft.dart';
import 'package:djournal/features/money/domain/receipt_parser.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late MoneyRepository repo;
  final now = DateTime(2026, 10, 22, 9, 30);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = MoneyRepository(db);
    for (final (name, type) in [('BCA', 'bank'), ('GoPay', 'ewallet')]) {
      await repo.addWallet(name: name, type: type, openingBalance: 0);
    }
  });
  tearDown(() => db.close());

  Future<MoneySnapshot> snap() async => MoneySnapshot(
    wallets: await repo.watchWallets().first,
    categories: await repo.watchCategories().first,
    transactions: await repo.watchTransactions().first,
    budgets: await repo.watchBudgets().first,
  );

  ReceiptScan scan({
    String merchant = 'Toko Contoh',
    DateTime? at,
    bool hasTime = false,
    String method = '',
    String items = '',
    String text = '',
  }) => ReceiptScan(
    choices: const [ReceiptTotal(25000, 'Total')],
    sure: true,
    merchant: merchant,
    when: at,
    hasTime: hasTime,
    method: method,
    items: items,
    text: text,
  );

  Future<String?> walletOf(ReceiptScan s, {String? preferred}) async {
    final m = await snap();
    final d = receiptDraft(s, m, now: now, walletId: preferred);
    return m.walletById[d.walletId]?.name;
  }

  Future<String?> categoryOf(ReceiptScan s) async {
    final m = await snap();
    return m.categoryById[receiptDraft(s, m, now: now).categoryId]?.systemKey;
  }

  test('dompet: nama di metode bayar menang atas nama lain di struk', () async {
    expect(
      await walletOf(scan(method: 'metode gopay', text: 'bca gopay')),
      'GoPay',
    );
  });

  test('dompet: "cash" memakai dompet jenis tunai', () async {
    expect(await walletOf(scan(method: 'cash 50.000')), 'Tunai');
  });

  test(
    'dompet: tidak disebut memakai pilihan user, selain itu ditanya',
    () async {
      final m = await snap();
      final gopay = m.wallets.firstWhere((w) => w.name == 'GoPay').id;
      expect(await walletOf(scan(), preferred: gopay), 'GoPay');
      expect(await walletOf(scan()), isNull);
    },
  );

  group('dompet dari struk aplikasi', () {
    Future<String?> payer(List<String> rows) async =>
        walletOf(parseReceipt(_lines(rows), now: now));

    const seabank = [
      'SeaBank',
      'Transaksi Berhasil',
      'Rp30.000',
      'Dari',
      'BUDI CONTOH',
      'SeaBank 1234',
      'Ke',
      'KOPI SENJA',
      'BCA 9876',
      'Waktu | 22 Okt 2026 08:15',
    ];

    test('rekening asal, bukan rekening tujuan', () async {
      await repo.addWallet(name: 'Sea Bank', type: 'bank', openingBalance: 0);
      expect(await payer(seabank), 'Sea Bank');
    });

    test('dompetnya belum ada: kosong, nama aplikasinya disebut', () async {
      final d = receiptDraft(
        parseReceipt(_lines(seabank), now: now),
        await snap(),
        now: now,
      );
      expect(d.walletId, isNull);
      expect(d.payApp, 'SeaBank');
      expect(d.note, 'Kopi Senja');
    });

    test('nama dompet ditambah kata lain', () async {
      await repo.addWallet(name: 'Jago Utama', type: 'bank', openingBalance: 0);
      expect(
        await payer([
          'Transaksi Berhasil',
          'Rp45.000',
          'Dibayar ke',
          'Warung Contoh',
          'Sumber dana',
          'Kantong Utama',
          'Bank Jago',
        ]),
        'Jago Utama',
      );
    });

    test('ShopeePay disebut tanpa label', () async {
      await repo.addWallet(
        name: 'ShopeePay',
        type: 'ewallet',
        openingBalance: 0,
      );
      expect(
        await payer(['ShopeePay', 'Pembayaran Berhasil', 'Rp18.000', 'Toko A']),
        'ShopeePay',
      );
    });

    test('"sumber dana" bukan dompet DANA', () async {
      await repo.addWallet(name: 'DANA', type: 'ewallet', openingBalance: 0);
      expect(await payer(['Rp5.000', 'Sumber dana | BCA 1234']), 'BCA');
      expect(await payer(['Rp5.000', 'Sumber dana | DANA']), 'DANA');
    });

    test('dua dompet di bank yang sama: ditanya', () async {
      await repo.addWallet(name: 'BCA Gaji', type: 'bank', openingBalance: 0);
      expect(await payer(['Rp5.000', 'Metode | BCA']), isNull);
    });

    test('non-tunai tidak masuk dompet tunai', () async {
      expect(await payer(['Rp5.000', 'Metode | Non Tunai']), isNull);
      expect(await payer(['Rp5.000', 'Metode | QRIS']), isNull);
    });
  });

  test('kategori: minimarket dan barang belanja', () async {
    expect(await categoryOf(scan(merchant: 'Segar Mart')), 'shopping');
    expect(await categoryOf(scan(items: 'beras 5 kg 68.500')), 'shopping');
    expect(await categoryOf(scan(merchant: 'Kopi Senja')), 'food');
    expect(await categoryOf(scan()), 'other');
  });

  for (final (merchant, key) in [
    ('Kenangan Coffee Contoh', 'food'),
    ('RM Padang Contoh', 'food'),
    ('SPBU Pertamina 34', 'transport'),
    ('Alfamart Contoh', 'shopping'),
    ('Indomaret Contoh', 'shopping'),
    ('Tokopedia', 'shopping'),
    ('PLN Prabayar', 'bills'),
    ('Telkomsel', 'bills'),
    ('Netflix.com', 'entertainment'),
    ('Budi Contoh', 'other'),
  ]) {
    test('kategori: $merchant', () async {
      expect(await categoryOf(scan(merchant: merchant)), key);
    });
  }

  test('kategori: pilihan user dulu menang, kecuali Lainnya', () async {
    Future<void> past(String key, int day) async {
      final m = await snap();
      await repo.saveTransaction(
        type: 'expense',
        amount: 1000,
        walletId: m.wallets.first.id,
        categoryId: m.categories.firstWhere((c) => c.systemKey == key).id,
        note: 'Alfamart Contoh',
        occurredAt: DateTime(2026, 10, day),
      );
    }

    await past('other', 2);
    expect(await categoryOf(scan(merchant: 'Alfamart Contoh')), 'shopping');
    await past('food', 1);
    expect(await categoryOf(scan(merchant: 'Alfamart Contoh')), 'food');
  });

  test(
    'waktu: tanggal tanpa jam memakai jam sekarang kalau hari ini',
    () async {
      final m = await snap();
      DateTime when(ReceiptScan s) => receiptDraft(s, m, now: now).occurredAt;
      expect(when(scan(at: DateTime(2026, 10, 22))), now);
      expect(
        when(scan(at: DateTime(2026, 10, 20))),
        DateTime(2026, 10, 20, 12),
      );
      expect(when(scan()), now);
      final exact = DateTime(2026, 10, 21, 18, 42);
      expect(when(scan(at: exact, hasTime: true)), exact);
    },
  );

  group('struk ganda', () {
    final at = DateTime(2026, 10, 21, 18, 42);

    Future<bool> duplicate(
      ReceiptScan s, {
      String note = 'Toko Contoh',
      int amount = 25000,
    }) async {
      final id = await repo.saveTransaction(
        type: 'expense',
        amount: amount,
        walletId: (await snap()).wallets.first.id,
        categoryId: null,
        note: note,
        occurredAt: at,
      );
      final m = await snap();
      final found = receiptDuplicate(s, receiptDraft(s, m, now: now), m);
      if (found != null) expect(found.id, id);
      return found != null;
    }

    test('nominal dan jam sama', () async {
      expect(
        await duplicate(scan(at: at, hasTime: true), note: 'sudah diubah'),
        isTrue,
      );
    });
    test('jam beda = belanja lain', () async {
      final later = at.add(const Duration(minutes: 5));
      expect(await duplicate(scan(at: later, hasTime: true)), isFalse);
    });
    test('tanpa jam: toko, nominal, dan hari sama', () async {
      expect(await duplicate(scan(at: DateTime(2026, 10, 21))), isTrue);
    });
    test('tanpa jam, toko lain', () async {
      expect(
        await duplicate(scan(at: DateTime(2026, 10, 21)), note: 'Kafe'),
        isFalse,
      );
    });
    test('nominal beda', () async {
      expect(
        await duplicate(scan(at: at, hasTime: true), amount: 1000),
        isFalse,
      );
    });
  });
}

/// Satu teks per baris; `|` memisahkan kolom kiri dan kanan.
List<ReceiptLine> _lines(List<String> rows) => [
  for (final (y, row) in rows.indexed)
    for (final (x, part) in row.split('|').indexed)
      ReceiptLine(
        part.trim(),
        left: x * 300,
        top: y * 40,
        right: x * 300 + 200,
        bottom: y * 40 + 24,
      ),
];
