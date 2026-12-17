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
import '../data/bill_repository.dart';
import '../domain/money_snapshot.dart';
import 'bill_detail_sheet.dart';
import 'bill_form_sheet.dart';
import 'money_wallets_view.dart';
import 'money_widgets.dart';

/// Awalan catatan transaksi yang dibuat saat tagihan dibayar.
const billPaymentPrefix = 'Bayar Tagihan: ';

/// Tanggal jatuh tempo [bill] yang jatuh di bulan [month] (tanggal 1),
/// termasuk pengulangan berikutnya.
List<String> billDueDatesIn(Bill bill, DateTime month) {
  final key = toMonthKey(month);
  final out = <String>[];
  String? d = bill.isPaid ? null : bill.dueDate;
  for (var i = 0; d != null && i < 24; i++) {
    final k = d.substring(0, 7);
    if (k.compareTo(key) > 0) break;
    if (k == key) out.add(d);
    d = BillRepository.nextDueDate(d, bill.repeatInterval);
  }
  return out;
}

/// Kalender tagihan (R.9): titik di tanggal jatuh tempo dan tanggal bayar.
class BillsCalendarScreen extends ConsumerStatefulWidget {
  const BillsCalendarScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const BillsCalendarScreen()),
  );

  @override
  ConsumerState<BillsCalendarScreen> createState() =>
      _BillsCalendarScreenState();
}

class _BillsCalendarScreenState extends ConsumerState<BillsCalendarScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final snap = ref.watch(moneySnapshotProvider).value;
    final hide = ref.watch(hideAmountsProvider).value ?? false;
    final bills = ref.watch(billsProvider).value ?? const <Bill>[];
    final key = toMonthKey(_month);
    final due = <String, int>{};
    var left = 0;
    for (final b in bills) {
      for (final d in billDueDatesIn(b, _month)) {
        due[d] = (due[d] ?? 0) + 1;
        left += b.amount;
      }
    }
    final paidDays = <String>{};
    var paid = 0;
    for (final tx in snap?.inMonth(key) ?? const <MoneyTx>[]) {
      if (tx.type == 'expense' &&
          (tx.note?.startsWith(billPaymentPrefix) ?? false)) {
        paidDays.add(tx.localDate);
        paid += tx.amount;
      }
    }
    final upcoming = [
      for (final b in bills)
        if (!b.isPaid) b,
    ]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final thisMonth = DateTime(now.year, now.month);

    return Scaffold(
      appBar: AppBar(title: Text(l.billsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.sm,
          AppSpace.xl,
          AppSpace.xl,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('MMMM y', context.localeTag).format(_month),
                      style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      l.billsPaidLeft(
                        rupiah(paid, hide: hide),
                        rupiah(left, hide: hide),
                      ),
                      style: t.bodySmall?.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              RoundButton(
                icon: Icons.chevron_left_rounded,
                size: 36,
                tooltip: l.prevMonth,
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month - 1),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              RoundButton(
                icon: Icons.chevron_right_rounded,
                size: 36,
                tooltip: l.nextMonth,
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month + 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpace.md),
            child: _MonthGrid(
              month: _month,
              today: _month == thisMonth ? now.day : null,
              due: due,
              paid: paidDays,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          SectionTitle(
            l.billsUpcoming,
            action: l.billsCount(upcoming.length),
            onAction: null,
          ),
          const SizedBox(height: AppSpace.sm),
          if (upcoming.isEmpty)
            AppCard(
              child: Text(
                l.billsEmpty,
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
            )
          else
            RowsCard(
              children: [
                for (final b in upcoming)
                  _BillRow(bill: b, snap: snap, hide: hide, now: now),
              ],
            ),
          const SizedBox(height: AppSpace.xl),
          FilledButton(
            onPressed: () => BillFormSheet.open(context),
            child: Text(l.billsNew),
          ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.today,
    required this.due,
    required this.paid,
  });

  final DateTime month;
  final int? today;
  final Map<String, int> due;
  final Set<String> paid;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final tag = context.localeTag;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final lead = DateTime(month.year, month.month).weekday - 1;
    final cells = lead + days;
    final rows = (cells / 7).ceil();
    final dayStyle = t.bodyMedium?.copyWith(fontSize: AppFontSize.body);
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: FitText(
                    DateFormat.E(tag).format(DateTime(2024, 1, 1 + i)),
                    style: t.bodySmall?.copyWith(color: c.muted),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final d = r * 7 + col - lead + 1;
                      if (d < 1 || d > days) return const SizedBox(height: 42);
                      final date = toLocalDate(
                        DateTime(month.year, month.month, d),
                      );
                      final isToday = d == today;
                      final isDue = due.containsKey(date);
                      final soon =
                          isDue && today != null && d - today! <= 1 && d >= today!;
                      return SizedBox(
                        height: 42,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isToday
                                    ? c.primary
                                    : soon
                                    ? c.primarySoft
                                    : null,
                              ),
                              child: FitText(
                                '$d',
                                style: dayStyle?.copyWith(
                                  color: isToday
                                      ? c.onPrimary
                                      : soon
                                      ? c.onPrimarySoft
                                      : c.ink,
                                  fontWeight: isToday || soon
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDue
                                    ? (soon ? c.expense : c.warning)
                                    : paid.contains(date)
                                    ? c.primary
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.bill,
    required this.snap,
    required this.hide,
    required this.now,
  });

  final Bill bill;
  final MoneySnapshot? snap;
  final bool hide;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final cat = bill.categoryId == null
        ? null
        : snap?.categoryById[bill.categoryId!];
    final wallet = bill.walletId == null
        ? null
        : snap?.walletById[bill.walletId!];
    final day = DateTime.tryParse(bill.dueDate)?.day;
    final repeat = switch (bill.repeatInterval) {
      'monthly' when day != null => l.billEveryMonthDay(day),
      'yearly' => l.billEveryYear,
      _ => l.billOnce,
    };
    return InkWell(
      onTap: () =>
          BillDetailSheet.open(context, bill: bill, now: now, moneySnap: snap),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        child: Row(
          children: [
            if (cat != null)
              CategoryBadge(category: cat, size: 40)
            else
              SoftIcon(Icons.receipt_long_outlined, size: 40),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bill.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    [if (wallet != null) wallet.name, repeat].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall?.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  rupiah(bill.amount, hide: hide),
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.xxs),
                BillDueBadge(dueDate: bill.dueDate, now: now),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
