import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/format.dart';
import '../../../../core/theme.dart';
import '../../../../core/tokens.dart';
import '../../../../core/widgets/common.dart';
import '../../../../providers.dart';
import '../../../money/domain/daily_allowance.dart';
import '../../../money/domain/global_budget.dart';
import '../../../money/domain/money_snapshot.dart';
import '../../../money/presentation/global_budget_sheet.dart';

/// Kartu "Jatah aman hari ini": sisa target siklus gajian dibagi rata
/// sampai gajian berikutnya. Menggantikan target harian.
class DailyAllowanceCard extends ConsumerWidget {
  const DailyAllowanceCard({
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
    final c = context.colors;
    final a = DailyAllowance.of(
      snapshot: snapshot,
      target: monthlyTarget(ref, snapshot, now),
      now: now,
    );
    String rp(int v) => rupiah(v, hide: hideAmounts);

    final header = Row(
      children: [
        Expanded(
          child: Text(
            l.allowanceTitle,
            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        TextButton(
          onPressed: () => GlobalBudgetSheet.open(context),
          style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
          child: Text(l.allowanceSet),
        ),
      ],
    );

    if (!a.hasTarget) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            Text(
              l.allowanceEmpty,
              style: t.bodySmall?.copyWith(
                color: c.muted,
                fontSize: AppFontSize.body,
              ),
            ),
          ],
        ),
      );
    }

    final (color, label) = switch (a.level) {
      BudgetAlertLevel.safe => (c.primary, l.allowanceSafe),
      BudgetAlertLevel.warning => (c.warning, l.allowanceNear),
      BudgetAlertLevel.danger => (c.expense, l.allowanceOver),
    };
    final pct = (a.ratio * 100).round();
    final over = a.leftToday < 0;
    final line1 = a.isLastDay
        ? (over
              ? l.allowanceLastDayOver(rp(-a.leftToday))
              : l.allowanceLastDay(rp(a.leftToday)))
        : (over
              ? l.allowanceOverLine(rp(-a.leftToday), rp(a.tomorrow))
              : l.allowanceLeft(rp(a.leftToday), rp(a.tomorrow)));
    final line2 = l.allowanceRemaining(
      rp(a.remaining < 0 ? 0 : a.remaining),
      a.daysLeft,
      DateFormat('d MMM', context.localeTag).format(a.nextPayday),
    );
    final lead = t.bodySmall?.copyWith(
      color: c.muted,
      fontSize: AppFontSize.body,
      height: 1.5,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FitText(
                  rp(a.today),
                  style: t.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 26,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.sm,
                  vertical: AppSpace.xxs,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  label,
                  style: t.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Semantics(
            label: l.allowanceTrack(pct),
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: AnimatedProgressBar(
                value: a.ratio.clamp(0, 1).toDouble(),
                minHeight: 8,
                backgroundColor: c.track,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            l.allowanceSpentToday(rp(a.spentToday)),
            style: t.bodySmall?.copyWith(color: c.muted),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(line1, style: lead),
          const SizedBox(height: AppSpace.xs),
          Text(line2, style: lead),
        ],
      ),
    );
  }
}

/// Target per siklus gajian: target bulanan global, atau total budget
/// kategori kalau target global belum diatur.
int monthlyTarget(WidgetRef ref, MoneySnapshot snapshot, DateTime now) {
  final limit = ref.watch(globalBudgetProvider).monthlyLimit;
  return limit > 0 ? limit : snapshot.totalBudget(snapshot.periodKeyOf(now));
}
