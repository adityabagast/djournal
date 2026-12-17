import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/features/money/domain/money_snapshot.dart';
import 'package:djournal/features/money/domain/quick_capture.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

MoneySnapshot _snap({List<MoneyTx> txs = const []}) => MoneySnapshot(
  wallets: [
    fxWallet('cash', 'Tunai'),
    fxWallet('bca', 'Rekening Utama', type: 'bank'),
    fxWallet('gp', 'Dompet Digital', type: 'ewallet', color: 'tpl:gopay'),
  ],
  categories: [
    fxCategory('food', 'Makan', systemKey: 'food'),
    fxCategory('other', 'Lainnya', systemKey: 'other'),
    fxCategory('salary', 'Gaji', kind: 'income', systemKey: 'salary'),
    fxCategory('oi', 'Lainnya', kind: 'income', systemKey: 'other_income'),
  ],
  transactions: txs,
);

void main() {
  group('quickAmount', () {
    test('angka kecil dianggap ribuan, satuan dikenali', () {
      expect(quickAmount('28', null), 28000);
      expect(quickAmount('28', 'rb'), 28000);
      expect(quickAmount('28', 'K'), 28000);
      expect(quickAmount('1,5', 'jt'), 1500000);
      expect(quickAmount('28.000', null), 28000);
      expect(quickAmount('1.250.000', null), 1250000);
      expect(quickAmount('12500', null), 12500);
      expect(quickAmount('0', null), isNull);
    });
  });

  group('parseQuickLines', () {
    test('satu baris per transaksi: nominal, dompet, kategori', () {
      final lines = parseQuickLines(
        'kopi 28 gopay\nparkir 2rb\n\nhalo',
        _snap(),
      );
      expect(lines, hasLength(2));
      final kopi = lines.first;
      expect(kopi.note, 'Kopi');
      expect(kopi.amount, 28000);
      expect(kopi.type, 'expense');
      expect(kopi.walletId, 'gp');
      expect(kopi.categoryId, 'food');
      expect(kopi.categorySure, isTrue);
      // Kategori belum yakin: sementara "Lainnya", dompet pertama.
      final parkir = lines.last;
      expect(parkir.walletId, 'cash');
      expect(parkir.categoryId, 'other');
      expect(parkir.categorySure, isFalse);
    });

    test('kata pemasukan dan mode Masuk', () {
      final gaji = parseQuickLines('gaji 5jt rekening', _snap()).single;
      expect(gaji.type, 'income');
      expect(gaji.walletId, 'bca');
      expect(gaji.categoryId, 'salary');
      final lain = parseQuickLines('jual buku 40', _snap()).single;
      expect(lain.type, 'income');
      final mode = parseQuickLines('kembalian 5', _snap(), mode: 'income');
      expect(mode.single.type, 'income');
    });

    test('dua dompet + "ke" jadi transfer', () {
      final t = parseQuickLines(
        'isi saldo 100 dari rekening ke gopay',
        _snap(),
      ).single;
      expect(t.isTransfer, isTrue);
      expect(t.walletId, 'bca');
      expect(t.toWalletId, 'gp');
      expect(t.isComplete, isTrue);
      expect(t.note, 'Isi saldo');
      // Mode Pindah tanpa dompet tujuan belum lengkap.
      final half = parseQuickLines('tarik 50 bca', _snap(), mode: 'transfer');
      expect(half.single.isComplete, isFalse);
    });

    test('tanpa dompet tidak ada hasil; kunci stabil per baris', () {
      final empty = MoneySnapshot(
        wallets: const [],
        categories: const [],
        transactions: const [],
      );
      expect(parseQuickLines('kopi 28', empty), isEmpty);
      final a = parseQuickLines('kopi 28\nteh 5', _snap());
      final b = parseQuickLines('kopi 28\nteh 6', _snap());
      expect(a.first.key, b.first.key);
      expect(a.last.key, isNot(b.last.key));
    });
  });

  test('saran Beranda: catatan+nominal yang dicatat 2× atau lebih', () {
    final now = DateTime(2026, 11, 20);
    final snap = _snap(
      txs: [
        for (final d in ['2026-11-01', '2026-11-05', '2026-11-09'])
          fxTx('expense', 28000, d, note: 'Kopi'),
        for (final d in ['2026-11-02', '2026-11-03'])
          fxTx('expense', 15000, d, note: 'Ojek'),
        fxTx('expense', 99000, '2026-11-04', note: 'Sekali'),
        // Lebih dari 60 hari lalu tidak dihitung.
        for (final d in ['2026-08-01', '2026-08-02'])
          fxTx('expense', 5000, d, note: 'Lama'),
        fxTx('income', 28000, '2026-11-06', note: 'Kopi'),
      ],
    );
    expect(frequentExpenses(snap, now), [
      (note: 'Kopi', amount: 28000),
      (note: 'Ojek', amount: 15000),
    ]);
    expect(frequentExpenses(snap, now, limit: 1), hasLength(1));
  });
}
