import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/features/money/domain/daily_allowance.dart';
import 'package:djournal/features/money/domain/global_budget.dart';
import 'package:djournal/features/money/domain/money_snapshot.dart';
import 'package:djournal/features/money/domain/pay_cycle.dart';
import 'package:flutter_test/flutter_test.dart';

MoneyTx _tx(String id, String date, int amount, {String type = 'expense'}) {
  final d = DateTime.parse('$date 10:00:00');
  return MoneyTx(
    id: id,
    type: type,
    amount: amount,
    walletId: 'w',
    occurredAt: d,
    localDate: date,
    createdAt: d,
    updatedAt: d,
    isDirty: false,
  );
}

MoneySnapshot _snap(List<MoneyTx> txs, int payday) => MoneySnapshot(
  wallets: const [],
  categories: const [],
  transactions: txs,
  cycle: PayCycle(payday),
);

void main() {
  group('PayCycle', () {
    test('gajian tanggal 1 sama dengan bulan kalender', () {
      const c = PayCycle();
      expect(c.keyOf(DateTime(2026, 12, 5)), '2026-12');
      expect(c.localRangeOf('2026-12'), ('2026-12-01', '2027-01-01'));
    });

    test('gajian > 15 diberi label bulan berikutnya', () {
      const c = PayCycle(25);
      expect(c.startOf(DateTime(2026, 12, 5)), DateTime(2026, 11, 25));
      expect(c.keyOf(DateTime(2026, 12, 5)), '2026-12');
      expect(c.keyOf(DateTime(2026, 12, 25)), '2027-01');
      expect(c.localRangeOf('2026-12'), ('2026-11-25', '2026-12-25'));
    });

    test('gajian ≤ 15 diberi label bulan mulainya', () {
      const c = PayCycle(10);
      expect(c.keyOf(DateTime(2026, 12, 5)), '2026-11');
      expect(c.localRangeOf('2026-11'), ('2026-11-10', '2026-12-10'));
    });

    test('tanggal yang tidak ada memakai hari terakhir bulan', () {
      const c = PayCycle(31);
      expect(c.startOf(DateTime(2026, 3, 15)), DateTime(2026, 2, 28));
      expect(c.nextStart(DateTime(2026, 2, 28)), DateTime(2026, 3, 31));
      expect(c.keyOf(DateTime(2026, 2, 27)), '2026-02');
      expect(c.localRangeOf('2026-03'), ('2026-02-28', '2026-03-31'));
    });

    test('snapshot menghitung pengeluaran per siklus', () {
      final txs = [
        _tx('a', '2026-11-24', 10000),
        _tx('b', '2026-11-25', 20000),
        _tx('c', '2026-12-24', 30000),
        _tx('d', '2026-12-25', 40000),
      ];
      final snap = _snap(txs, 25);
      expect(snap.inPeriod('2026-12').map((t) => t.id), ['b', 'c']);
      expect(_snap(txs, 1).inPeriod('2026-12').map((t) => t.id), ['c', 'd']);
    });
  });

  group('DailyAllowance', () {
    test('sisa target dibagi rata sampai gajian, bulat ke bawah per 100', () {
      final snap = _snap([
        _tx('a', '2026-11-26', 982000),
        _tx('b', '2026-12-05', 85000),
        _tx('c', '2026-12-05', 500000, type: 'income'),
      ], 25);
      final a = DailyAllowance.of(
        snapshot: snap,
        target: 4000000,
        now: DateTime(2026, 12, 5, 9),
      );
      expect(a.spentBefore, 982000);
      expect(a.spentToday, 85000);
      expect(a.daysLeft, 20);
      expect(a.nextPayday, DateTime(2026, 12, 25));
      expect(a.today, 150900); // 3.018.000 / 20
      expect(a.leftToday, 65900);
      expect(a.tomorrow, 154300); // 2.933.000 / 19
      expect(a.level, BudgetAlertLevel.safe);
    });

    test('lewat jatah dan hari terakhir siklus', () {
      final snap = _snap([_tx('a', '2026-12-24', 200000)], 25);
      final a = DailyAllowance.of(
        snapshot: snap,
        target: 3000000,
        now: DateTime(2026, 12, 24),
      );
      expect(a.isLastDay, isTrue);
      expect(a.today, 3000000);
      expect(a.tomorrow, 0);
      expect(a.level, BudgetAlertLevel.safe);

      final over = DailyAllowance.of(
        snapshot: _snap([_tx('a', '2026-12-05', 200000)], 1),
        target: 2700000,
        now: DateTime(2026, 12, 5),
      );
      expect(over.today, 100000); // 2.700.000 / 27
      expect(over.leftToday, -100000);
      expect(over.level, BudgetAlertLevel.danger);
    });

    test('target habis sebelum hari ini: jatah 0', () {
      final a = DailyAllowance.of(
        snapshot: _snap([_tx('a', '2026-12-01', 5000000)], 1),
        target: 4000000,
        now: DateTime(2026, 12, 5),
      );
      expect(a.today, 0);
      expect(a.level, BudgetAlertLevel.danger);
    });
  });
}
