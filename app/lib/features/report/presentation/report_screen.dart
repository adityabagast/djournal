import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../domain/insights.dart';
import '../../money/domain/money_snapshot.dart';
import '../../money/domain/pay_cycle.dart';
import '../../../providers.dart';
import '../../../core/widgets/common.dart';
import '../../money/presentation/money_widgets.dart';
import '../../../core/widgets/mascot.dart';
import '../../money/presentation/budget_screen.dart';

import 'report_charts.dart';
import '../../../core/tokens.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  /// Siklus yang dipilih (bulan label siklus gajian); null = siklus berjalan.
  DateTime? _picked;
  int _chartViewIndex = 0; // 0: Kategori, 1: Mingguan
  String? _selectedCategoryId;

  void _shiftMonth(DateTime current, int delta) {
    setState(() {
      _picked = DateTime(current.year, current.month + delta);
      _selectedCategoryId = null;
    });
  }

  void _jumpToThisMonth() {
    setState(() {
      _picked = null;
      _selectedCategoryId = null;
    });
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
        final month = snap.inPeriod(monthKey).toList();
        final monthIn = MoneySnapshot.sumOf(month, 'income');
        final monthOut = MoneySnapshot.sumOf(month, 'expense');
        final net = monthIn - monthOut;
        // Kategori yang punya pengeluaran atau budget bulan ini.
        final budgetRows =
            [
                for (final c in snap.allCategories.where(
                  (c) => c.kind == 'expense',
                ))
                  (
                    c,
                    snap.spentIn(c.id, monthKey),
                    snap.budgetFor(c.id, monthKey),
                  ),
              ].where((r) => r.$2 > 0 || r.$3 > 0).toList()
              ..sort((a, b) => b.$2.compareTo(a.$2));
        final insight = moodSpending(entries, snap);

        Widget row(
          String label,
          String value, {
          Color? color,
          bool last = false,
          bool bold = false,
        }) => Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(bottom: BorderSide(color: context.colors.divider)),
          ),
          child: Row(
            children: [
              Expanded(
                child: FitText(
                  label,
                  style: TextStyle(
                    color: bold ? context.colors.ink : context.colors.muted,
                    fontWeight: bold ? FontWeight.w600 : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.45,
                ),
                child: FitText(
                  value,
                  alignment: Alignment.centerRight,
                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                ),
              ),
            ],
          ),
        );

        final chartItems = [
          for (final (c, spent, _) in budgetRows)
            if (spent > 0)
              CategorySpend(
                category: c,
                spent: spent,
                percentage: (spent * 100.0 / monthOut),
              ),
        ];

        final header = ScreenHeader(
          overline: cycle.isCalendar
              ? DateFormat('MMMM y', context.localeTag).format(selectedMonth)
              : '${DateFormat('MMMM y', context.localeTag).format(selectedMonth)}'
                    ' · ${cycleRangeLabel(cycleStart, cycleEnd, context.localeTag)}',
          title: l.navReport,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isCurrentMonth)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpace.xxs),
                  child: TextButton(
                    onPressed: _jumpToThisMonth,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.sm,
                        vertical: AppSpace.xs,
                      ),
                      minimumSize: const Size(0, 32),
                      textStyle: const TextStyle(
                        fontSize: AppFontSize.meta,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(l.thisMonth),
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: l.prevMonth,
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonth(selectedMonth, -1),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: l.nextMonth,
                visualDensity: VisualDensity.compact,
                onPressed: isCurrentMonth
                    ? null
                    : () => _shiftMonth(selectedMonth, 1),
              ),
            ],
          ),
        );

        final budgetMoodCard = _BudgetMood(
          hasSpending: monthOut > 0,
          hasBudget: budgetRows.any((r) => r.$3 > 0),
          overBudget: [
            for (final (cat, spent, budget) in budgetRows)
              if (budget > 0 && spent > budget) categoryLabel(l, cat),
          ],
        );

        final overviewCard = AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.sm),
          child: Column(
            children: [
              row(
                l.income,
                rupiah(monthIn, hide: hideAmounts),
                color: context.colors.income,
              ),
              row(
                l.expense,
                rupiah(monthOut, hide: hideAmounts),
                color: context.colors.expense,
              ),
              row(
                l.net,
                signedRupiah(net, hide: hideAmounts),
                last: true,
                bold: true,
              ),
            ],
          ),
        );

        final chartsCard = AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  Text(
                    l.chartExpenseAnalysis,
                    style: t.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(
                        value: 0,
                        label: Text(
                          l.chartDistribution,
                          style: const TextStyle(
                            fontSize: AppFontSize.meta,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ButtonSegment(
                        value: 1,
                        label: Text(
                          l.chartWeekly,
                          style: const TextStyle(
                            fontSize: AppFontSize.meta,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    selected: {_chartViewIndex},
                    onSelectionChanged: (set) =>
                        setState(() => _chartViewIndex = set.first),
                    showSelectedIcon: false,
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.xs),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.lg),
              if (monthOut == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
                  child: Center(child: EmptyNote(l.reportEmpty)),
                )
              else if (_chartViewIndex == 0)
                ExpenseDonutChart(
                  items: chartItems,
                  totalSpent: monthOut,
                  hideAmounts: hideAmounts,
                  selectedCategoryId: _selectedCategoryId,
                  onSelectCategory: (id) =>
                      setState(() => _selectedCategoryId = id),
                )
              else
                WeeklyBarChart(
                  monthTransactions: month,
                  start: cycleStart,
                  end: cycleEnd,
                  hideAmounts: hideAmounts,
                ),
            ],
          ),
        );

        final budgetCard = AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.budgetPerCategory,
                      style: t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => BudgetScreen.open(context),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      textStyle: buttonTextStyle(
                        context,
                        const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    child: Text(l.manage),
                  ),
                ],
              ),
              if (budgetRows.isEmpty) EmptyNote(l.reportEmpty),
              for (final (cat, spent, budget) in budgetRows) ...[
                const SizedBox(height: AppSpace.md),
                BudgetRow(category: cat, spent: spent, budget: budget),
              ],
            ],
          ),
        );

        final moodSpendingCard = _MoodSpendingCard(
          good: insight.good,
          low: insight.low,
        );

        if (context.isWide) {
          return ListView(
            padding: context.screenPadding,
            children: [
              header,
              const SizedBox(height: AppSpace.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column: Grafik & Budget per Kategori
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        chartsCard,
                        const SizedBox(height: AppSpace.lg),
                        budgetCard,
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.lg),
                  // Right Column: Ringkasan Saldo & Mood
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        overviewCard,
                        const SizedBox(height: AppSpace.lg),
                        budgetMoodCard,
                        const SizedBox(height: AppSpace.lg),
                        moodSpendingCard,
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
            budgetMoodCard,
            const SizedBox(height: AppSpace.lg),
            overviewCard,
            const SizedBox(height: AppSpace.lg),
            chartsCard,
            const SizedBox(height: AppSpace.lg),
            budgetCard,
            const SizedBox(height: AppSpace.lg),
            moodSpendingCard,
          ],
        );
      },
    );
  }
}

class _MoodSpendingCard extends ConsumerWidget {
  const _MoodSpendingCard({required this.good, required this.low});

  final int? good;
  final int? low;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;
    final deep = context.colors.isDark
        ? context.colors.onPrimarySoft
        : const Color(0xFF143F34);

    final text = switch ((good, low)) {
      (final g?, final b?) when b > g => l.insightSpendWhenLow,
      (_?, _?) => l.insightSpendWhenGood,
      _ => l.insightNeedMore,
    };

    Widget stat(String label, int? value) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: t.bodySmall?.copyWith(color: context.colors.muted),
            ),
            Text(
              value == null ? l.noData : rupiah(value, hide: hideAmounts),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: context.colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.moodSpending,
            style: t.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: deep,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                stat(l.avgGoodMood, good),
                const SizedBox(width: AppSpace.md),
                stat(l.avgLowMood, low),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(text, style: t.bodyMedium?.copyWith(color: deep)),
        ],
      ),
    );
  }
}

/// Kartu maskot di atas laporan: ringkasan kondisi budget bulan ini.
class _BudgetMood extends StatelessWidget {
  const _BudgetMood({
    required this.hasSpending,
    required this.hasBudget,
    required this.overBudget,
  });

  final bool hasSpending;
  final bool hasBudget;

  /// Nama kategori yang pengeluarannya melewati budget.
  final List<String> overBudget;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final (pose, tint, title, body) = !hasSpending
        ? (
            MascotPose.tidur,
            MascotTint.sky,
            l.mascotReportEmptyTitle,
            l.mascotReportEmptyBody,
          )
        : overBudget.isNotEmpty
        ? (
            MascotPose.sedih,
            MascotTint.rose,
            l.mascotBudgetOverTitle(overBudget.length),
            l.mascotBudgetOverBody(overBudget.join(', ')),
          )
        : !hasBudget
        ? (
            MascotPose.koin,
            MascotTint.lemon,
            l.mascotNoBudgetTitle,
            l.mascotNoBudgetBody,
          )
        : (
            MascotPose.senang,
            MascotTint.pink,
            l.mascotBudgetOkTitle,
            l.mascotBudgetOkBody,
          );

    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.sm, AppSpace.md, AppSpace.lg, AppSpace.md),
      decoration: BoxDecoration(
        color: context.colors.tint(tint),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Mascot(pose, size: 80),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  body,
                  style: t.bodySmall?.copyWith(color: context.colors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
