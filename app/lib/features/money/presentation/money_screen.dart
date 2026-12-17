import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/mascot.dart';
import '../../../providers.dart';
import '../../search/data/search.dart';
import '../../search/presentation/search_screen.dart';
import '../domain/money_calendar.dart';
import '../domain/money_snapshot.dart';
import 'money_budget_view.dart';
import 'money_calendar_card.dart';
import 'money_wallets_view.dart';
import 'money_widgets.dart';
import 'tx_detail_sheet.dart';
import 'tx_form_screen.dart';

/// Tab Uang (R.3, R.4, R.8): Dompet | Anggaran | Riwayat.
class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final segment = ref.watch(moneySegmentProvider);
    final snapAsync = ref.watch(moneySnapshotProvider);
    final header = Row(
      children: [
        Text(
          l.navMoneyShort,
          style: t.headlineSmall?.copyWith(
            fontSize: AppFontSize.display,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: AppSpace.lg),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: PillSegments<MoneySegment>(
                key: const Key('moneySegments'),
                values: MoneySegment.values,
                labels: [l.wallets, l.budgetTab, l.historyTab],
                selected: segment,
                expand: false,
                onChanged: ref.read(moneySegmentProvider.notifier).set,
              ),
            ),
          ),
        ),
      ],
    );
    return snapAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (snap) {
        final body = switch (segment) {
          MoneySegment.wallets => MoneyWalletsView(snap: snap),
          MoneySegment.budget => MoneyBudgetView(snap: snap),
          MoneySegment.history => _HistoryView(snap: snap),
        };
        return ListView(
          key: PageStorageKey('money-${segment.name}'),
          padding: context.screenPadding,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    const SizedBox(height: AppSpace.lg),
                    body,
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Riwayat transaksi: cari, saring, kalender, dan daftar per hari.
class _HistoryView extends ConsumerStatefulWidget {
  const _HistoryView({required this.snap});

  final MoneySnapshot snap;

  @override
  ConsumerState<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends ConsumerState<_HistoryView> {
  /// null = semua, 'expense', 'income', 'transfer'
  String? _filter;

  /// Bulan yang dibuka (tanggal 1); null = bulan ini.
  DateTime? _month;

  /// Tanggal kalender yang dipilih ("YYYY-MM-DD"); null = semua hari.
  String? _day;

  bool _calendar = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final snap = widget.snap;
    final hide = ref.watch(hideAmountsProvider).value ?? false;
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final viewMonth = _month ?? thisMonth;
    final monthKey = toMonthKey(viewMonth);
    final month = snap.inMonth(monthKey).toList();
    final filtered = snap.transactions
        .where(
          (tx) =>
              (_filter == null || tx.type == _filter) &&
              (_day != null
                  ? tx.localDate == _day
                  : tx.localDate.substring(0, 7).compareTo(monthKey) <= 0),
        )
        .toList();
    final dayIsEmpty = _day != null && snap.onDate(_day!).isEmpty;
    final firstMonth = snap.transactions.isEmpty
        ? monthKey
        : snap.transactions.last.localDate.substring(0, 7);
    final groups = <String, List<MoneyTx>>{};
    for (final tx in filtered) {
      groups.putIfAbsent(tx.localDate, () => []).add(tx);
    }
    String short(int v) => hide ? '•••' : 'Rp${shortAmount(v)}';
    final monthOut = MoneySnapshot.sumOf(month, 'expense');
    final monthIn = MoneySnapshot.sumOf(month, 'income');

    final chips = Row(
      children: [
        RoundButton(
          icon: Icons.search_rounded,
          size: 36,
          iconSize: 18,
          tooltip: l.search,
          onPressed: () =>
              SearchScreen.open(context, scope: SearchScope.transactions),
        ),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AppSpace.sm,
              children: [
                for (final (key, text) in [
                  (null, l.filterAll),
                  ('expense', l.segOut),
                  ('income', l.segIn),
                  ('transfer', l.segMove),
                ])
                  Pill(
                    text,
                    background: _filter == key ? c.primary : c.surface,
                    foreground: _filter == key ? c.onPrimary : c.ink,
                    onTap: () => setState(() => _filter = key),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        RoundButton(
          key: const Key('historyCalendar'),
          icon: Icons.calendar_month_outlined,
          size: 36,
          iconSize: 18,
          tone: _calendar ? RoundTone.soft : RoundTone.surface,
          tooltip: l.billsCalendar,
          onPressed: () => setState(() {
            _calendar = !_calendar;
            if (!_calendar) _day = null;
          }),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        chips,
        if (_calendar) ...[
          const SizedBox(height: AppSpace.md),
          MoneyCalendarCard(
            month: viewMonth,
            totals: dailyTotals(snap, monthKey),
            selectedDate: _day,
            hideAmounts: hide,
            canGoPrev: monthKey.compareTo(firstMonth) > 0,
            canGoNext: viewMonth.isBefore(thisMonth),
            onPrev: () => setState(() {
              _month = DateTime(viewMonth.year, viewMonth.month - 1);
              _day = null;
            }),
            onNext: () => setState(() {
              _month = DateTime(viewMonth.year, viewMonth.month + 1);
              _day = null;
            }),
            onPick: (d) => setState(() => _day = d),
          ),
        ],
        const SizedBox(height: AppSpace.md),
        CapsLabel(
          l.historyMonthCount(
            DateFormat('MMMM y', context.localeTag).format(viewMonth),
            month.length,
          ),
          trailing: Text(
            '−${short(monthOut)} · +${short(monthIn)}',
            style: t.bodySmall?.copyWith(
              fontSize: AppFontSize.meta,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        if (snap.transactions.isEmpty)
          MascotEmpty(
            pose: MascotPose.koin,
            tint: MascotTint.lemon,
            title: l.mascotTxEmptyTitle,
            message: l.mascotTxEmptyBody,
            size: 160,
            action: FilledButton(
              onPressed: () => TxFormScreen.open(context),
              child: Text(l.mascotRecordTx),
            ),
          )
        else if (groups.isEmpty)
          MascotEmpty(
            pose: MascotPose.mencari,
            tint: MascotTint.sky,
            title: l.mascotFilterEmptyTitle,
            message: dayIsEmpty ? l.calDayEmpty : l.mascotFilterEmptyBody,
            size: 140,
            action: dayIsEmpty
                ? FilledButton.tonal(
                    onPressed: () => TxFormScreen.open(
                      context,
                      initialDate: _recordAt(_day!),
                    ),
                    child: Text('+ ${l.calRecord}'),
                  )
                : null,
          ),
        for (final entry in groups.entries) ...[
          _DayHeader(
            localDate: entry.key,
            total:
                MoneySnapshot.sumOf(entry.value, 'income') -
                MoneySnapshot.sumOf(entry.value, 'expense'),
            hide: hide,
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.xs,
            ),
            child: Column(
              children: [
                for (var i = 0; i < entry.value.length; i++)
                  TxRow(
                    tx: entry.value[i],
                    snapshot: snap,
                    showDivider: i < entry.value.length - 1,
                    onTap: () => TxDetailSheet.open(context, entry.value[i]),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
        ],
      ],
    );
  }

  /// Tanggal [localDate] dengan jam sekarang, untuk catat dari kalender.
  DateTime _recordAt(String localDate) {
    final d = parseLocalDate(localDate);
    final now = DateTime.now();
    return DateTime(d.year, d.month, d.day, now.hour, now.minute);
  }
}

/// "Hari ini  Rabu, 17 Des" di kiri, total bersih hari itu di kanan.
class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.localDate,
    required this.total,
    required this.hide,
  });

  final String localDate;
  final int total;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final tag = context.localeTag;
    final date = parseLocalDate(localDate);
    final now = DateTime.now();
    final today = localDate == toLocalDate(now);
    final yesterday =
        localDate == toLocalDate(DateTime(now.year, now.month, now.day - 1));
    final title = today
        ? l.today
        : yesterday
        ? l.yesterday
        : DateFormat('EEEE', tag).format(date);
    final sub = today || yesterday
        ? DateFormat('EEEE, d MMM', tag).format(date)
        : DateFormat(
            date.year == now.year ? 'd MMM' : 'd MMM y',
            tag,
          ).format(date);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xs,
        0,
        AppSpace.xs,
        AppSpace.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            title,
            style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
          ),
          if (total != 0)
            Text(
              signedRupiah(total, hide: hide, explicitPlus: true),
              style: t.bodySmall?.copyWith(
                color: c.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }
}
