import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/press_scale.dart';
import '../../../providers.dart';
import '../domain/money_snapshot.dart';
import '../domain/wallet_cover.dart';
import 'bill_detail_sheet.dart';
import 'bill_form_sheet.dart';
import 'bills_calendar_screen.dart';
import 'wallet_card_face.dart';
import 'wallet_detail_screen.dart';
import 'wallet_form_sheet.dart';
import 'wallets_screen.dart';

/// Uang › Dompet (R.3): total saldo, tunai vs bank, tumpukan kartu, dan
/// tagihan terdekat.
class MoneyWalletsView extends ConsumerWidget {
  const MoneyWalletsView({super.key, required this.snap});

  final MoneySnapshot snap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final hide = ref.watch(hideAmountsProvider).value ?? false;
    final now = DateTime.now();
    final month = snap.inMonth(toMonthKey(now)).toList();
    final change =
        MoneySnapshot.sumOf(month, 'income') -
        MoneySnapshot.sumOf(month, 'expense');
    final prevMonth = DateFormat(
      'MMMM',
      context.localeTag,
    ).format(DateTime(now.year, now.month - 1));
    var cash = 0, other = 0;
    for (final w in snap.wallets) {
      if (w.type == 'cash') {
        cash += snap.balanceOf(w.id);
      } else {
        other += snap.balanceOf(w.id);
      }
    }

    Widget small(String label, int value) => Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FitText(
              label,
              style: t.bodySmall?.copyWith(color: c.muted, fontSize: AppFontSize.meta),
            ),
            const SizedBox(height: AppSpace.xxs),
            FitText(
              signedRupiah(value, hide: hide),
              style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              l.totalBalance,
              style: t.bodySmall?.copyWith(
                color: c.muted,
                fontSize: AppFontSize.body,
              ),
            ),
            IconButton(
              tooltip: hide ? l.showAmounts : l.hideAmounts,
              visualDensity: VisualDensity.compact,
              onPressed: () => ref
                  .read(settingsRepositoryProvider)
                  .set('hide_amounts', hide ? 'false' : 'true'),
              icon: Icon(
                hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 18,
                color: c.muted,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => WalletsScreen.open(context),
              style: TextButton.styleFrom(foregroundColor: c.onPrimarySoft),
              child: Text(l.manageAction),
            ),
          ],
        ),
        FitText(
          signedRupiah(snap.totalBalance, hide: hide),
          style: t.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 32,
            letterSpacing: -0.5,
          ),
        ),
        if (change != 0 && !hide)
          Text(
            l.balanceVsLastMonth(
              signedRupiah(change, explicitPlus: true),
              prevMonth,
            ),
            style: t.bodySmall?.copyWith(
              color: change > 0 ? c.income : c.expense,
              fontSize: AppFontSize.meta,
              fontWeight: FontWeight.w500,
            ),
          ),
        const SizedBox(height: AppSpace.lg),
        Row(
          children: [
            small(l.walletTypeCash, cash),
            const SizedBox(width: AppSpace.md),
            small(l.bankAndEwallet, other),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        if (snap.wallets.isEmpty)
          OutlinedButton.icon(
            onPressed: () => WalletFormSheet.open(context),
            icon: const Icon(Icons.add),
            label: Text(l.addWallet),
          )
        else
          WalletStack(snap: snap, hide: hide),
        const SizedBox(height: AppSpace.xl),
        SectionTitle(
          l.billsNearest,
          action: l.billsCalendar,
          onAction: () => BillsCalendarScreen.open(context),
        ),
        const SizedBox(height: AppSpace.sm),
        _NearestBills(snap: snap, hide: hide, now: now),
      ],
    );
  }
}

/// Kartu dompet bertumpuk: yang di atas hanya tampak pita namanya, kartu
/// terakhir terbuka penuh.
class WalletStack extends StatelessWidget {
  const WalletStack({super.key, required this.snap, required this.hide});

  final MoneySnapshot snap;
  final bool hide;

  static const strip = 60.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final wallets = snap.wallets;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth.clamp(0.0, 460.0);
        final h = w / walletCardAspect;
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final step = strip * scale.clamp(1.0, 1.4);
        return Center(
          child: SizedBox(
            width: w,
            height: step * (wallets.length - 1) + h,
            child: Stack(
              children: [
                for (final (i, wallet) in wallets.indexed)
                  Positioned(
                    top: step * i,
                    left: 0,
                    right: 0,
                    height: h,
                    child: Semantics(
                      button: true,
                      label: l.walletOpenActivity(wallet.name),
                      child: PressTap(
                        onTap: () => WalletDetailScreen.open(context, wallet.id),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: walletSmallShadow,
                          ),
                          child: i == wallets.length - 1
                              ? WalletCard(
                                  wallet: wallet,
                                  balance: snap.balanceOf(wallet.id),
                                )
                              : _StripCard(
                                  wallet: wallet,
                                  balance: snap.balanceOf(wallet.id),
                                  hide: hide,
                                ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Kartu yang tertutup kartu lain: nama dan saldo di pita atasnya.
class _StripCard extends ConsumerWidget {
  const _StripCard({
    required this.wallet,
    required this.balance,
    required this.hide,
  });

  final Wallet wallet;
  final int balance;
  final bool hide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look =
        ref.watch(walletCardLookProvider(wallet.id)).value ??
        const WalletCardLook();
    final cover = WalletCover.parse(wallet.color, wallet.type);
    final hasLogo = cover.kind == CoverKind.template && look.imagePath == null;
    const white = TextStyle(
      color: Colors.white,
      shadows: [Shadow(color: Color(0x40000000), blurRadius: 2)],
    );
    final name = Text(
      wallet.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: white.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    );
    final amount = Text(
      signedRupiah(balance, hide: hide || look.hideBalance),
      maxLines: 1,
      style: white.copyWith(
        fontSize: AppFontSize.bodyLg,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        WalletCardFace(
          name: '',
          typeLabel: '',
          balanceLabel: '',
          balanceText: '',
          cover: cover,
          look: look.copyWith(text: CardText.none),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.xl, 18, AppSpace.xl, 0),
          child: Align(
            alignment: Alignment.topLeft,
            // Logo template ada di kanan atas: saldo turun ke bawah nama.
            child: hasLogo
                ? FractionallySizedBox(
                    widthFactor: 0.62,
                    alignment: Alignment.topLeft,
                    child: name,
                  )
                : Row(
                    children: [
                      Expanded(child: name),
                      const SizedBox(width: AppSpace.md),
                      amount,
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _NearestBills extends ConsumerWidget {
  const _NearestBills({
    required this.snap,
    required this.hide,
    required this.now,
  });

  final MoneySnapshot snap;
  final bool hide;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final bills = ref.watch(unpaidBillsProvider).value ?? const <Bill>[];
    if (bills.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Expanded(
              child: Text(
                l.billsEmpty,
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
            ),
            TextButton(
              onPressed: () => BillFormSheet.open(context),
              child: Text(l.billsAdd),
            ),
          ],
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, b) in bills.take(2).indexed) ...[
          if (i > 0) const SizedBox(width: AppSpace.md),
          Expanded(
            child: AppCard(
              padding: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppCard.radius),
                onTap: () => BillDetailSheet.open(
                  context,
                  bill: b,
                  now: now,
                  moneySnap: snap,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BillDueBadge(dueDate: b.dueDate, now: now),
                      const SizedBox(height: AppSpace.sm),
                      Text(
                        b.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      FitText(
                        rupiah(b.amount, hide: hide),
                        style: t.bodySmall?.copyWith(
                          color: c.muted,
                          fontSize: AppFontSize.body,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        if (bills.length == 1) ...[
          const SizedBox(width: AppSpace.md),
          const Expanded(child: SizedBox()),
        ],
      ],
    );
  }
}

/// Hari menuju jatuh tempo [dueDate] (YYYY-MM-DD) dari [now].
int billDaysLeft(String dueDate, DateTime now) {
  final due = DateTime.tryParse(dueDate);
  if (due == null) return 99;
  return DateTime(due.year, due.month, due.day)
      .difference(DateTime(now.year, now.month, now.day))
      .inDays;
}

/// Lencana jatuh tempo: "Besok" merah, "5 hari lagi" kuning.
class BillDueBadge extends StatelessWidget {
  const BillDueBadge({super.key, required this.dueDate, required this.now});

  final String dueDate;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final d = billDaysLeft(dueDate, now);
    final text = switch (d) {
      < 0 => l.billOverdue(-d),
      0 => l.today,
      1 => l.tomorrow,
      _ => l.billInDays(d),
    };
    final urgent = d <= 1;
    return Pill(
      text,
      dense: true,
      background: urgent ? c.dangerSoft : c.warnSoft,
      foreground: urgent ? c.onDangerSoft : c.onWarnSoft,
    );
  }
}
