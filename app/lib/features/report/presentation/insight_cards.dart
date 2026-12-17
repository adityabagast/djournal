import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../providers.dart';
import '../../money/domain/money_calendar.dart';
import '../../money/domain/money_snapshot.dart';
import '../../money/presentation/money_widgets.dart';
import '../../today/domain/progress.dart';

/// Warna kategori di bilah pengeluaran: urutan tetap, sisanya abu-abu.
List<Color> spendColors(AppPalette c) => [
  c.warning,
  c.expense,
  c.blue,
  c.primary,
];

/// Pengeluaran bulan ini, banding bulan lalu, dan bilah per kategori (R.5).
class SpendingCard extends StatelessWidget {
  const SpendingCard({
    super.key,
    required this.snap,
    required this.monthKey,
    required this.prevKey,
    required this.prevLabel,
    required this.hide,
    this.onTap,
  });

  final MoneySnapshot snap;
  final String monthKey;
  final String prevKey;
  final String prevLabel;
  final bool hide;

  /// Buka rincian bulan ini.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final month = snap.inPeriod(monthKey).toList();
    final out = MoneySnapshot.sumOf(month, 'expense');
    final prev = MoneySnapshot.sumOf(snap.inPeriod(prevKey), 'expense');
    final byRoot = <String, int>{};
    for (final tx in month) {
      if (tx.type != 'expense' || tx.categoryId == null) continue;
      final root = snap.rootIdOf(tx.categoryId!);
      byRoot[root] = (byRoot[root] ?? 0) + tx.amount;
    }
    final sorted = byRoot.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final colors = spendColors(c);
    final top = sorted.take(colors.length).toList();
    final rest = out - top.fold<int>(0, (s, e) => s + e.value);
    final parts = [
      for (final (i, e) in top.indexed) (colors[i], e.value, e.key),
      if (rest > 0) (c.faint, rest, null),
    ];
    final pct = prev > 0 ? ((out - prev) * 100 / prev).round() : null;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.expense,
                style: t.bodySmall?.copyWith(
                  color: c.muted,
                  fontSize: AppFontSize.body,
                ),
              ),
            ),
            if (onTap != null) ...[
              Text(
                l.reportDetails,
                style: TextStyle(
                  fontSize: AppFontSize.body,
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 20, color: c.primary),
            ],
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: FitText(
                rupiah(out, hide: hide),
                style: t.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 26,
                ),
              ),
            ),
            if (pct != null && pct != 0) ...[
              const SizedBox(width: AppSpace.md),
              Flexible(
                child: Text(
                  pct < 0
                      ? l.spendLessThan(-pct, prevLabel)
                      : l.spendMoreThan(pct, prevLabel),
                  textAlign: TextAlign.end,
                  style: t.bodySmall?.copyWith(
                    color: pct < 0 ? c.income : c.expense,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (out > 0) ...[
          const SizedBox(height: AppSpace.md),
          SizedBox(
            height: 10,
            child: Row(
              children: [
                for (final (i, (color, v, _)) in parts.indexed)
                  Expanded(
                    flex: (v * 1000 ~/ out).clamp(1, 1000),
                    child: Container(
                      margin: EdgeInsets.only(left: i == 0 ? 0 : 3),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Wrap(
            spacing: AppSpace.md,
            runSpacing: AppSpace.xs,
            children: [
              for (final (color, v, id) in parts)
                if (id != null && v * 100 >= out)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpace.xs),
                      Text(
                        '${categoryLabel(l, snap.categoryById[id]!)} '
                        '${(v * 100 / out).round()}%',
                        style: t.bodySmall?.copyWith(color: color),
                      ),
                    ],
                  ),
            ],
          ),
        ],
      ],
    );
    return AppCard(
      padding: onTap == null
          ? const EdgeInsets.all(AppSpace.xl)
          : EdgeInsets.zero,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppCard.radius),
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.xl),
                child: content,
              ),
            ),
    );
  }
}

/// Level, XP, dan empat lencana.
class AchievementsCard extends ConsumerWidget {
  const AchievementsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final p = ref.watch(progressProvider);
    if (p == null) return const SizedBox.shrink();
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.achievementsTitle,
                  style: t.titleSmall?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l.levelXpLong(p.level, p.xp),
                style: t.bodySmall?.copyWith(
                  color: c.warning,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final b in p.badges) Expanded(child: _Badge(badge: b)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.badge});

  final ProgressBadge badge;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final (icon, bg, fg, label) = switch (badge.kind) {
      BadgeKind.streak => (
        Icons.local_fire_department_rounded,
        c.flameSoft,
        c.flame,
        l.badgeStreak(badge.value),
      ),
      BadgeKind.frugalWeek => (
        Icons.check_rounded,
        c.primarySoft,
        c.primary,
        l.badgeFrugalWeek,
      ),
      BadgeKind.journals => (
        Icons.menu_book_outlined,
        c.warnSoft,
        c.warning,
        l.badgeJournals,
      ),
      BadgeKind.debtFree => (
        Icons.verified_outlined,
        c.primarySoft,
        c.income,
        l.badgeDebtFree,
      ),
    };
    final on = badge.earned;
    return Semantics(
      label: '$label, ${on ? l.badgeEarned : l.badgeLocked}',
      excludeSemantics: true,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: on ? bg : c.track,
              shape: BoxShape.circle,
            ),
            child: Icon(
              on ? icon : Icons.lock_outline_rounded,
              size: 26,
              color: on ? fg : c.faint,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: t.bodySmall?.copyWith(
              fontSize: AppFontSize.caption,
              fontWeight: on ? FontWeight.w500 : FontWeight.w400,
              color: on ? c.ink : c.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Hari dalam seminggu dengan rata-rata pengeluaran tertinggi.
typedef BusiestDay = ({int weekday, int average, double ratio, String? rootId});

BusiestDay? busiestDay(MoneySnapshot snap, String monthKey) {
  final sum = List.filled(8, 0);
  final days = List.filled(8, 0);
  final rootByDay = List.generate(8, (_) => <String, int>{});
  final (start, end) = snap.cycle.rangeOf(monthKey);
  final today = DateTime.now();
  for (
    var d = start;
    !d.isAfter(end) && !d.isAfter(today);
    d = DateTime(d.year, d.month, d.day + 1)
  ) {
    days[d.weekday]++;
  }
  for (final tx in snap.inPeriod(monthKey)) {
    if (tx.type != 'expense') continue;
    final wd = parseLocalDate(tx.localDate).weekday;
    sum[wd] += tx.amount;
    if (tx.categoryId == null) continue;
    final r = snap.rootIdOf(tx.categoryId!);
    rootByDay[wd][r] = (rootByDay[wd][r] ?? 0) + tx.amount;
  }
  var best = 0;
  for (var w = 1; w <= 7; w++) {
    if (days[w] == 0) continue;
    if (best == 0 || sum[w] / days[w] > sum[best] / days[best]) best = w;
  }
  if (best == 0 || days[best] < 2) return null;
  final avg = sum[best] ~/ days[best];
  var otherSum = 0, otherDays = 0;
  for (var w = 1; w <= 7; w++) {
    if (w == best) continue;
    otherSum += sum[w];
    otherDays += days[w];
  }
  final otherAvg = otherDays == 0 ? 0 : otherSum / otherDays;
  if (avg == 0 || otherAvg == 0) return null;
  final ratio = avg / otherAvg;
  if (ratio < 1.3) return null;
  final top = rootByDay[best].entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return (
    weekday: best,
    average: avg,
    ratio: ratio,
    rootId: top.firstOrNull?.key,
  );
}

class BusiestDayCard extends StatelessWidget {
  const BusiestDayCard({
    super.key,
    required this.snap,
    required this.monthKey,
    required this.hide,
  });

  final MoneySnapshot snap;
  final String monthKey;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final b = busiestDay(snap, monthKey);
    if (b == null) return const SizedBox.shrink();
    final day = DateFormat(
      'EEEE',
      context.localeTag,
    ).format(DateTime(2024, 1, b.weekday));
    final cat = b.rootId == null ? null : snap.categoryById[b.rootId!];
    final ratio = NumberFormat('#0.#', context.localeTag).format(b.ratio);
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SoftIcon(
            Icons.auto_awesome_rounded,
            color: c.warning,
            background: c.warnSoft,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.busiestDayTitle(day),
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  [
                    l.busiestDayAvg(
                      hide ? '•••' : 'Rp${shortAmount(b.average)}',
                      ratio,
                    ),
                    if (cat != null) l.busiestDayMost(categoryLabel(l, cat)),
                  ].join(' '),
                  style: t.bodySmall?.copyWith(
                    color: c.muted,
                    fontSize: AppFontSize.body,
                    height: 1.45,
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

/// Peta hari tercatat: hijau tua = catat uang dan tulis jurnal.
class RecordedDaysCard extends StatelessWidget {
  const RecordedDaysCard({
    super.key,
    required this.snap,
    required this.entries,
    required this.month,
  });

  final MoneySnapshot snap;
  final List<JournalEntry> entries;

  /// Tanggal 1 bulan kalender yang ditampilkan.
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final key = toMonthKey(month);
    final money = {
      for (final tx in snap.transactions)
        if (tx.localDate.startsWith(key)) tx.localDate,
    };
    final journal = {
      for (final e in entries)
        if (e.entryDate.startsWith(key)) e.entryDate,
    };
    final days = DateTime(month.year, month.month + 1, 0).day;
    final isThis = month.year == now.year && month.month == now.month;
    final until = isThis ? now.day : days;
    var recorded = 0;
    for (var d = 1; d <= until; d++) {
      final k = toLocalDate(DateTime(month.year, month.month, d));
      if (money.contains(k) || journal.contains(k)) recorded++;
    }
    final lead = DateTime(month.year, month.month).weekday - 1;
    final rows = ((lead + days) / 7).ceil();
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.recordedDaysTitle,
                  style: t.titleSmall?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l.recordedDaysCount(recorded, until),
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          for (var r = 0; r < rows; r++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  for (var col = 0; col < 7; col++) ...[
                    if (col > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final d = r * 7 + col - lead + 1;
                          if (d < 1 || d > days) {
                            return const SizedBox(height: 26);
                          }
                          final k = toLocalDate(
                            DateTime(month.year, month.month, d),
                          );
                          final both = money.contains(k) && journal.contains(k);
                          final one = money.contains(k) || journal.contains(k);
                          final future = d > until;
                          final today = isThis && d == now.day;
                          return Tooltip(
                            message: '$d',
                            child: Container(
                              height: 26,
                              decoration: BoxDecoration(
                                color: future
                                    ? c.divider
                                    : both
                                    ? c.primary
                                    : one
                                    ? c.heat
                                    : c.heatLow,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xs + 2,
                                ),
                                border: today
                                    ? Border.all(color: c.ink, width: 2)
                                    : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: AppSpace.xs),
          Text(
            l.recordedDaysLegend,
            style: t.bodySmall?.copyWith(
              color: c.muted,
              fontSize: AppFontSize.caption,
            ),
          ),
        ],
      ),
    );
  }
}
