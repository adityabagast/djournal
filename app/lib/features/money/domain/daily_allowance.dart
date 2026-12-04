import '../../../core/format.dart';
import 'global_budget.dart';
import 'money_snapshot.dart';

/// Jatah aman per hari: sisa target siklus dibagi rata sampai gajian
/// berikutnya. Dibulatkan ke bawah per Rp 100 supaya tidak melebihi target.
class DailyAllowance {
  const DailyAllowance({
    required this.target,
    required this.spentBefore,
    required this.spentToday,
    required this.daysLeft,
    required this.nextPayday,
  });

  /// Hitung untuk hari [now]. [target] = target per siklus; 0 = belum diatur.
  factory DailyAllowance.of({
    required MoneySnapshot snapshot,
    required int target,
    required DateTime now,
  }) {
    final cycle = snapshot.cycle;
    final start = cycle.startOf(now);
    final next = cycle.nextStart(start);
    final today = DateTime(now.year, now.month, now.day);
    final todayStr = toLocalDate(today);
    final from = toLocalDate(start);
    var before = 0;
    var onToday = 0;
    for (final t in snapshot.transactions) {
      if (t.type != 'expense') continue;
      final d = t.localDate;
      if (d == todayStr) {
        onToday += t.amount;
      } else if (d.compareTo(from) >= 0 && d.compareTo(todayStr) < 0) {
        before += t.amount;
      }
    }
    // Hitung hari dari komponen tanggal (aman dari pergantian jam musim panas).
    final days = DateTime.utc(
      next.year,
      next.month,
      next.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    return DailyAllowance(
      target: target,
      spentBefore: before,
      spentToday: onToday,
      daysLeft: days < 1 ? 1 : days,
      nextPayday: next,
    );
  }

  final int target;

  /// Pengeluaran di siklus ini sebelum hari ini.
  final int spentBefore;
  final int spentToday;

  /// Hari tersisa sampai gajian berikutnya, termasuk hari ini (≥ 1).
  final int daysLeft;
  final DateTime nextPayday;

  static int _floor100(int x) => x <= 0 ? 0 : x ~/ 100 * 100;

  bool get hasTarget => target > 0;

  /// Sisa target di awal hari ini.
  int get remaining => target - spentBefore;

  /// Jatah aman hari ini.
  int get today => _floor100(remaining ~/ daysLeft);

  /// Sisa jatah hari ini (minus = lewat jatah).
  int get leftToday => today - spentToday;

  /// Hari terakhir siklus: besok gajian.
  bool get isLastDay => daysLeft <= 1;

  /// Jatah besok kalau pengeluaran hari ini tetap segini.
  int get tomorrow =>
      isLastDay ? 0 : _floor100((remaining - spentToday) ~/ (daysLeft - 1));

  /// Porsi jatah hari ini yang sudah terpakai.
  double get ratio => today > 0 ? spentToday / today : 1;

  BudgetAlertLevel get level => ratio >= 1
      ? BudgetAlertLevel.danger
      : ratio >= 0.75
      ? BudgetAlertLevel.warning
      : BudgetAlertLevel.safe;
}
