import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/global_budget.dart';
import '../../../core/database/database_providers.dart';

/// Tanggal gajian (1–31, lokal, tidak disinkronkan). 1 = bulan kalender.
final paydayProvider = StreamProvider<int>((ref) {
  return ref
      .watch(settingsRepositoryProvider)
      .watch('payday')
      .map((val) => (int.tryParse(val ?? '') ?? 1).clamp(1, 31));
});

final weeklyBudgetLimitProvider = StreamProvider<int>((ref) {
  return ref
      .watch(settingsRepositoryProvider)
      .watch('budget_weekly_limit')
      .map((val) => int.tryParse(val ?? '') ?? 0);
});

final monthlyBudgetLimitProvider = StreamProvider<int>((ref) {
  return ref
      .watch(settingsRepositoryProvider)
      .watch('budget_monthly_limit')
      .map((val) => int.tryParse(val ?? '') ?? 0);
});

final globalBudgetProvider = Provider<GlobalBudget>((ref) {
  final weekly = ref.watch(weeklyBudgetLimitProvider).value ?? 0;
  final monthly = ref.watch(monthlyBudgetLimitProvider).value ?? 0;
  return GlobalBudget(weeklyLimit: weekly, monthlyLimit: monthly);
});

/// Periode kartu target budget. Target harian diganti jatah aman per hari.
enum BudgetPeriod { weekly, monthly }

class BudgetPeriodNotifier extends Notifier<BudgetPeriod> {
  @override
  BudgetPeriod build() => BudgetPeriod.monthly;

  void setPeriod(BudgetPeriod period) => state = period;
}

final budgetPeriodProvider =
    NotifierProvider<BudgetPeriodNotifier, BudgetPeriod>(
      BudgetPeriodNotifier.new,
    );
