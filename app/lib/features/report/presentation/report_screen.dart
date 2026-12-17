import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../money/domain/pay_cycle.dart';
import '../../../providers.dart';
import '../../../core/widgets/common.dart';
import 'report_detail_screen.dart';

import 'insight_cards.dart';
import '../../../core/tokens.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  /// Siklus yang dipilih (bulan label siklus gajian); null = siklus berjalan.
  DateTime? _picked;

  void _shiftMonth(DateTime current, int delta) {
    setState(() => _picked = DateTime(current.year, current.month + delta));
  }

  void _jumpToThisMonth() {
    setState(() => _picked = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final snapAsync = ref.watch(moneySnapshotProvider);
    final entries = ref.watch(journalEntriesProvider).value ?? const [];
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;
    final now = DateTime.now();
    final cycle = PayCycle(ref.watch(paydayProvider).value ?? 1);
    final current = parseLocalDate('${cycle.keyOf(now)}-01');
    final selectedMonth = _picked ?? current;
    final isCurrentMonth =
        selectedMonth.year == current.year &&
        selectedMonth.month == current.month;
    final monthKey = toMonthKey(selectedMonth);
    final (cycleStart, cycleEnd) = cycle.rangeOf(monthKey);

    return snapAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (snap) {
        final c = context.colors;
        final monthPill = Material(
          color: c.surface,
          shape: StadiumBorder(side: BorderSide(color: c.line)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
                tooltip: l.prevMonth,
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonth(selectedMonth, -1),
              ),
              InkWell(
                onTap: isCurrentMonth ? null : _jumpToThisMonth,
                child: Text(
                  DateFormat('MMMM y', context.localeTag).format(selectedMonth),
                  style: t.bodyMedium?.copyWith(
                    fontSize: AppFontSize.body,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                tooltip: l.nextMonth,
                visualDensity: VisualDensity.compact,
                onPressed: isCurrentMonth
                    ? null
                    : () => _shiftMonth(selectedMonth, 1),
              ),
            ],
          ),
        );
        final header = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.navInsight,
                    style: t.headlineSmall?.copyWith(
                      fontSize: AppFontSize.display,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Flexible(
                  flex: 0,
                  child: FittedBox(fit: BoxFit.scaleDown, child: monthPill),
                ),
              ],
            ),
            if (!cycle.isCalendar)
              Text(
                cycleRangeLabel(cycleStart, cycleEnd, context.localeTag),
                textAlign: TextAlign.end,
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
          ],
        );
        final prevMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
        final spendingCard = SpendingCard(
          snap: snap,
          monthKey: monthKey,
          prevKey: toMonthKey(prevMonth),
          prevLabel: DateFormat('MMMM', context.localeTag).format(prevMonth),
          hide: hideAmounts,
          onTap: () => ReportDetailScreen.open(
            context,
            month: isCurrentMonth ? null : selectedMonth,
          ),
        );
        const achievementsCard = AchievementsCard();
        final busiestCard = BusiestDayCard(
          snap: snap,
          monthKey: monthKey,
          hide: hideAmounts,
        );
        final recordedCard = RecordedDaysCard(
          snap: snap,
          entries: entries,
          month: selectedMonth,
        );
        final topCards = [
          spendingCard,
          const SizedBox(height: AppSpace.lg),
          achievementsCard,
          if (busiestDay(snap, monthKey) != null) ...[
            const SizedBox(height: AppSpace.lg),
            busiestCard,
          ],
          const SizedBox(height: AppSpace.lg),
          recordedCard,
        ];

        if (context.isWide) {
          return ListView(
            padding: context.screenPadding,
            children: [
              header,
              const SizedBox(height: AppSpace.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        spendingCard,
                        const SizedBox(height: AppSpace.lg),
                        achievementsCard,
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (busiestDay(snap, monthKey) != null) ...[
                          busiestCard,
                          const SizedBox(height: AppSpace.lg),
                        ],
                        recordedCard,
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        }

        return ListView(
          padding: context.screenPadding,
          children: [
            header,
            const SizedBox(height: AppSpace.lg),
            ...topCards,
          ],
        );
      },
    );
  }
}
