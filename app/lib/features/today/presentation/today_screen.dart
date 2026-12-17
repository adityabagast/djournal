import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/controls.dart';
import '../../journal/data/journal_repository.dart';
import '../../money/domain/money_snapshot.dart';
import '../../../providers.dart';
import '../../../core/widgets/common.dart';
import '../../money/presentation/money_widgets.dart';
import '../../../core/widgets/mascot.dart';
import '../../games/presentation/games_hub_screen.dart';
import '../../plan/presentation/plan_section.dart';
import '../../journal/presentation/entry_form_screen.dart';
import '../../journal/presentation/entry_rows.dart';
import '../../money/presentation/tx_detail_sheet.dart';
import '../../money/presentation/wallets_screen.dart';
import '../../update/presentation/update_card.dart';
import '../../reminders/presentation/upcoming_events_card.dart';
import 'widgets/budget_warning_banner.dart';
import 'widgets/home_cards.dart';
import '../../../core/tokens.dart';

/// Beranda (desain 2027): sisa aman hari ini, ketik cepat, misi, dan
/// linimasa hari ini. Rencana, pengingat, dan permainan di bawahnya.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final snapAsync = ref.watch(moneySnapshotProvider);
    final entries = ref.watch(journalEntriesProvider).value ?? const [];
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;
    final now = DateTime.now();
    final today = toLocalDate(now);

    return snapAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (snap) {
        final todayTx = snap.onDate(today).toList();
        final todayOut = MoneySnapshot.sumOf(todayTx, 'expense');
        final budget = snap.totalBudget(snap.periodKeyOf(now));

        // Linimasa: entri jurnal dan transaksi hari ini, jam terbaru dulu.
        final timeline = <(String, Widget Function(bool divider))>[
          for (final e in entries.where((e) => e.entryDate == today))
            (
              entrySortKey(e),
              (divider) => EntryTimelineRow(
                entry: e,
                showDivider: divider,
                onTap: () => EntryFormScreen.open(context, existing: e),
              ),
            ),
          for (final tx in todayTx)
            (
              hhmm(tx.occurredAt),
              (divider) => TxRow(
                tx: tx,
                snapshot: snap,
                leadingTime: true,
                showDivider: divider,
                onTap: () => TxDetailSheet.open(context, tx),
              ),
            ),
        ]..sort((a, b) => b.$1.compareTo(a.$1));

        final timelineCard = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(
              l.today,
              action: l.seeAllLink,
              onAction: () {
                ref.read(moneySegmentProvider.notifier).set(MoneySegment.history);
                ref.read(shellTabProvider.notifier).go(AppTab.money);
              },
            ),
            const SizedBox(height: AppSpace.sm),
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.xs,
              ),
              child: timeline.isEmpty
                  ? MascotEmpty(
                      pose: MascotPose.halo,
                      tint: MascotTint.mint,
                      title: l.mascotTodayEmptyTitle,
                      message: l.timelineEmpty,
                      size: 120,
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < timeline.length; i++)
                          timeline[i].$2(i < timeline.length - 1),
                      ],
                    ),
            ),
          ],
        );

        final main = <Widget>[
          SafeSpendCard(snapshot: snap, now: now, hide: hideAmounts),
          const SizedBox(height: AppSpace.lg),
          QuickTypeBox(snapshot: snap, now: now),
          const SizedBox(height: AppSpace.lg),
          const MissionsCard(),
          const SizedBox(height: AppSpace.lg),
          timelineCard,
        ];
        final extra = <Widget>[
          BudgetWarningBanner(snapshot: snap, now: now),
          const UpcomingEventsCard(),
          PlanSection(now: now),
          const SizedBox(height: AppSpace.lg),
          const RestCard(),
        ];

        return ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.xl,
            AppSpace.xl,
            context.bottomDockPadding,
          ),
          children: [
            HomeHeader(now: now),
            const SizedBox(height: AppSpace.lg),
            const UpdateCard(),
            if (context.isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: Column(children: main)),
                  const SizedBox(width: AppSpace.lg),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        _TodayWalletsCard(
                          snapshot: snap,
                          hideAmounts: hideAmounts,
                        ),
                        const SizedBox(height: AppSpace.lg),
                        _TodayTipCard(todayOut: todayOut, budget: budget),
                        const SizedBox(height: AppSpace.lg),
                        ...extra,
                      ],
                    ),
                  ),
                ],
              )
            else ...[
              ...main,
              const SizedBox(height: AppSpace.lg),
              ...extra,
            ],
          ],
        );
      },
    );
  }
}

class _TodayWalletsCard extends StatelessWidget {
  const _TodayWalletsCard({required this.snapshot, required this.hideAmounts});

  final MoneySnapshot snapshot;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final c = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l.wallets,
                style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              TextButton(
                onPressed: () => WalletsScreen.open(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.sm,
                    vertical: AppSpace.xs,
                  ),
                  minimumSize: const Size(0, 30),
                  textStyle: const TextStyle(
                    fontSize: AppFontSize.meta,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(l.manageAction),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          if (snapshot.wallets.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
              child: Text(
                'Belum ada dompet',
                style: TextStyle(color: c.muted, fontSize: AppFontSize.body),
              ),
            ),
          for (final w in snapshot.wallets) ...[
            Container(
              margin: const EdgeInsets.only(bottom: AppSpace.sm),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
              decoration: BoxDecoration(
                color: c.isDark ? c.subtle : const Color(0xFFF7FAF8),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: c.line),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Center(
                      child: Icon(
                        w.type == 'cash'
                            ? Icons.payments_outlined
                            : (w.type == 'bank'
                                  ? Icons.account_balance_outlined
                                  : Icons.phone_android_outlined),
                        size: 18,
                        color: c.onPrimarySoft,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          w.name,
                          style: const TextStyle(
                            fontSize: AppFontSize.body,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          w.type == 'cash'
                              ? 'Tunai'
                              : (w.type == 'bank' ? 'Rekening' : 'E-Wallet'),
                          style: TextStyle(fontSize: AppFontSize.caption, color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    rupiah(snapshot.balanceOf(w.id), hide: hideAmounts),
                    style: const TextStyle(
                      fontSize: AppFontSize.body,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TodayTipCard extends StatelessWidget {
  const _TodayTipCard({required this.todayOut, required this.budget});

  final int todayOut;
  final int budget;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final message = budget > 0 && todayOut > (budget ~/ 30)
        ? 'Pengeluaran hari ini sedikit di atas rata-rata harian. Tetap pantau catatanmu ya!'
        : 'Pengeluaran hari ini masih terkendali dan rapi. Semangat mencatat!';

    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: c.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Mascot(MascotPose.senang, size: 44),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips Hari Ini',
                  style: TextStyle(
                    fontSize: AppFontSize.body,
                    fontWeight: FontWeight.w700,
                    color: c.onPrimarySoft,
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  message,
                  style: TextStyle(fontSize: AppFontSize.meta, color: c.muted, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
