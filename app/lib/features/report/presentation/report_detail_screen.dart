import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../providers.dart';
import '../../money/domain/money_snapshot.dart';
import '../../money/domain/pay_cycle.dart';
import '../domain/insights.dart';
import 'report_charts.dart';

/// Rincian satu bulan (siklus gajian): pemasukan/pengeluaran/selisih,
/// grafik per minggu atau per kategori, dan suasana hati & belanja.
class ReportDetailScreen extends ConsumerStatefulWidget {
  const ReportDetailScreen({super.key, this.month, this.now});

  /// Bulan label siklus yang dibuka; null = siklus berjalan.
  final DateTime? month;

  /// Untuk tes; bawaan jam sekarang.
  final DateTime? now;

  static Future<void> open(BuildContext context, {DateTime? month}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ReportDetailScreen(month: month),
        ),
      );

  @override
  ConsumerState<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends ConsumerState<ReportDetailScreen> {
  late DateTime? _picked = widget.month;
  bool _byCategory = false;
  String? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final snap = ref.watch(moneySnapshotProvider).value;
    final entries = ref.watch(journalEntriesProvider).value ?? const [];
    final hide = ref.watch(hideAmountsProvider).value ?? false;
    final now = widget.now ?? DateTime.now();
    final cycle = PayCycle(ref.watch(paydayProvider).value ?? 1);
    final current = parseLocalDate('${cycle.keyOf(now)}-01');
    final months = [
      for (var i = 0; i < 12; i++) DateTime(current.year, current.month - i),
    ];
    final selected = _picked ?? current;
    final monthKey = toMonthKey(selected);
    final (start, end) = cycle.rangeOf(monthKey);
    String name(DateTime m, {bool year = false}) =>
        DateFormat(year ? 'MMMM y' : 'MMMM', context.localeTag).format(m);

    final monthPill = PopupMenuButton<DateTime>(
      tooltip: l.chooseMonth,
      onSelected: (m) => setState(() {
        _picked = m;
        _selectedCategoryId = null;
      }),
      itemBuilder: (_) => [
        for (final m in months)
          PopupMenuItem(value: m, child: Text(name(m, year: true))),
      ],
      child: DropPill(name(selected)),
    );

    if (snap == null) {
      return Scaffold(
        appBar: BackAppBar(title: l.reportDetails, actions: [monthPill]),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final month = snap.inPeriod(monthKey).toList();
    final monthIn = MoneySnapshot.sumOf(month, 'income');
    final monthOut = MoneySnapshot.sumOf(month, 'expense');
    final chartItems = <CategorySpend>[
      for (final cat in snap.allCategories.where((x) => x.kind == 'expense'))
        if (snap.spentIn(cat.id, monthKey) case final spent when spent > 0)
          CategorySpend(
            category: cat,
            spent: spent,
            percentage: spent * 100.0 / monthOut,
          ),
    ]..sort((a, b) => b.spent.compareTo(a.spent));
    final mood = moodSpending(entries, snap);

    return Scaffold(
      appBar: BackAppBar(title: l.reportDetails, actions: [monthPill]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.xs,
          AppSpace.lg,
          AppSpace.xxxl,
        ),
        children: [
          if (!cycle.isCalendar)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm),
              child: Text(
                cycleRangeLabel(start, end, context.localeTag),
                style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
              ),
            ),
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.xl,
              vertical: AppSpace.sm,
            ),
            child: Column(
              children: [
                _SumRow(
                  label: l.income,
                  value: '+${rupiah(monthIn, hide: hide)}',
                  color: c.income,
                ),
                _SumRow(
                  label: l.expense,
                  value: '−${rupiah(monthOut, hide: hide)}',
                  color: c.expense,
                ),
                Divider(height: AppSpace.sm, color: c.divider),
                _SumRow(
                  label: l.net,
                  value: signedRupiah(monthIn - monthOut, hide: hide),
                  color: c.ink,
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _byCategory ? l.spendPerCategory : l.spendPerWeek,
                  style: TextStyle(
                    fontSize: AppFontSize.title,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                PillSegments<bool>(
                  values: const [false, true],
                  labels: [l.chartWeekly, l.chartDistribution],
                  selected: _byCategory,
                  onChanged: (v) => setState(() => _byCategory = v),
                ),
                const SizedBox(height: AppSpace.lg),
                if (monthOut == 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
                    child: Center(child: EmptyNote(l.reportEmpty)),
                  )
                else if (_byCategory)
                  ExpenseDonutChart(
                    items: chartItems,
                    totalSpent: monthOut,
                    hideAmounts: hide,
                    selectedCategoryId: _selectedCategoryId,
                    onSelectCategory: (id) =>
                        setState(() => _selectedCategoryId = id),
                  )
                else
                  WeeklyBarChart(
                    monthTransactions: month,
                    start: start,
                    end: end,
                    hideAmounts: hide,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.moodSpending,
                  style: TextStyle(
                    fontSize: AppFontSize.title,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  switch ((mood.good, mood.low)) {
                    (final g?, final b?) when b > g => l.insightMoodLowMore(
                      rupiah(b, hide: hide),
                      rupiah(g, hide: hide),
                    ),
                    (final g?, final b?) => l.insightMoodGoodMore(
                      rupiah(g, hide: hide),
                      rupiah(b, hide: hide),
                    ),
                    _ => l.insightNeedMore,
                  },
                  style: TextStyle(
                    fontSize: AppFontSize.body,
                    height: 1.5,
                    color: c.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SumRow extends StatelessWidget {
  const _SumRow({
    required this.label,
    required this.value,
    required this.color,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
      child: Row(
        children: [
          Expanded(
            child: FitText(
              label,
              style: TextStyle(
                fontSize: AppFontSize.bodyLg,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                color: bold ? c.ink : c.muted,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Flexible(
            child: FitText(
              value,
              alignment: Alignment.centerRight,
              style: TextStyle(
                fontSize: AppFontSize.bodyLg,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
