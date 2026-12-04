import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format.dart';
import '../../../../core/theme.dart';
import '../../../money/domain/global_budget.dart';
import '../../../money/domain/money_snapshot.dart';
import '../../../../providers.dart';
import '../../../money/presentation/global_budget_sheet.dart';
import '../../../../core/tokens.dart';
import '../../../../core/widgets/common.dart';
import 'daily_allowance_card.dart';

/// Target budget mingguan / bulanan (bulanan = per siklus gajian).
/// Target harian diganti [DailyAllowanceCard].
class GlobalBudgetCard extends ConsumerWidget {
  const GlobalBudgetCard({
    super.key,
    required this.snapshot,
    required this.now,
    this.hideAmounts = false,
  });

  final MoneySnapshot snapshot;
  final DateTime now;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final period = ref.watch(budgetPeriodProvider);
    final globalBudget = ref.watch(globalBudgetProvider);

    final int spent;
    final int limit;
    switch (period) {
      case BudgetPeriod.weekly:
        // Minggu ini mulai Senin. Pakai komponen tanggal, bukan Duration,
        // supaya tidak meleset sehari saat pergantian jam musim panas.
        final monday = now.day - (now.weekday - 1);
        var weekTotal = 0;
        for (var i = 0; i < 7; i++) {
          final d = DateTime(now.year, now.month, monday + i);
          weekTotal += MoneySnapshot.sumOf(
            snapshot.onDate(toLocalDate(d)),
            'expense',
          );
        }
        spent = weekTotal;
        limit = globalBudget.weeklyLimit;
      case BudgetPeriod.monthly:
        spent = MoneySnapshot.sumOf(
          snapshot.inPeriod(snapshot.periodKeyOf(now)),
          'expense',
        );
        limit = monthlyTarget(ref, snapshot, now);
    }

    final alertLevel = GlobalBudget.alertLevelFor(spent, limit);
    final progress = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
    final pct = limit > 0 ? (spent * 100 / limit).round() : 0;
    final remaining = limit - spent;

    final progressColor = switch (alertLevel) {
      BudgetAlertLevel.safe => context.colors.primary,
      BudgetAlertLevel.warning => context.colors.warning,
      BudgetAlertLevel.danger => context.colors.expense,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.budgetTargetTitle,
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: () => GlobalBudgetSheet.open(context),
                style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                child: Text(l.allowanceSet),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Container(
            padding: const EdgeInsets.all(AppSpace.xxs),
            decoration: BoxDecoration(
              color: context.colors.subtle,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: context.colors.line),
            ),
            child: Row(
              children: [
                _segment(
                  context,
                  ref,
                  l.periodWeekly,
                  BudgetPeriod.weekly,
                  period,
                ),
                _segment(
                  context,
                  ref,
                  l.periodMonthly,
                  BudgetPeriod.monthly,
                  period,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              // Turun ke baris kedua kalau nominalnya panjang.
              Expanded(
                child: Wrap(
                  spacing: AppSpace.sm,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text(
                      rupiah(spent, hide: hideAmounts),
                      style: t.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.display,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.xs),
                      child: Text(
                        limit > 0
                            ? l.budgetOfTarget(rupiah(limit, hide: hideAmounts))
                            : l.budgetNoTarget,
                        style: t.bodySmall?.copyWith(
                          color: context.colors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (limit > 0)
                Text(
                  '$pct%',
                  style: t.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: progressColor,
                  ),
                ),
            ],
          ),
          if (limit > 0) ...[
            const SizedBox(height: AppSpace.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: AnimatedProgressBar(
                value: progress,
                minHeight: 8,
                backgroundColor: context.colors.track,
                color: progressColor,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpace.sm,
              children: [
                if (remaining >= 0)
                  Text(
                    l.budgetLeftLine(rupiah(remaining, hide: hideAmounts)),
                    style: t.bodySmall?.copyWith(
                      color: context.colors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  Text(
                    l.budgetOverLine(rupiah(-remaining, hide: hideAmounts)),
                    style: t.bodySmall?.copyWith(
                      color: context.colors.expense,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (alertLevel == BudgetAlertLevel.warning)
                  Text(
                    l.budgetNear,
                    style: t.bodySmall?.copyWith(
                      color: context.colors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else if (alertLevel == BudgetAlertLevel.danger)
                  Text(
                    l.budgetExceeded,
                    style: t.bodySmall?.copyWith(
                      color: context.colors.expense,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ] else ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              l.budgetSetHint,
              style: t.bodySmall?.copyWith(color: context.colors.muted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    WidgetRef ref,
    String label,
    BudgetPeriod target,
    BudgetPeriod current,
  ) {
    final isSelected = target == current;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: InkWell(
          onTap: () =>
              ref.read(budgetPeriodProvider.notifier).setPeriod(target),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            decoration: BoxDecoration(
              color: isSelected ? context.colors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: context.colors.shadow,
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: FitText(
              label,
              alignment: Alignment.center,
              style: TextStyle(
                fontSize: AppFontSize.meta,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? context.colors.ink : context.colors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
