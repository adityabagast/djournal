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
import '../domain/assets.dart';
import '../domain/money_snapshot.dart';
import '../domain/quick_capture.dart';
import 'asset_form_sheet.dart';
import 'budget_screen.dart';
import 'money_widgets.dart';
import 'wishlist_deposit_sheet.dart';
import 'wishlist_form_sheet.dart';

/// Warna kelompok aset di bilah kekayaan bersih.
Color assetKindColor(AppPalette c, AssetKind k) => switch (k) {
  AssetKind.deposit => c.blue,
  AssetKind.fund => c.heat,
  AssetKind.gold => c.gold,
  AssetKind.other => c.faint,
  AssetKind.debt => c.expense,
};

String assetKindLabel(BuildContext context, AssetKind k) {
  final l = context.l10n;
  return switch (k) {
    AssetKind.deposit => l.assetDeposit,
    AssetKind.fund => l.assetFund,
    AssetKind.gold => l.assetGold,
    AssetKind.other => l.assetOther,
    AssetKind.debt => l.assetDebt,
  };
}

/// Uang › Anggaran (R.4): kekayaan bersih, anggaran bulan ini, target.
class MoneyBudgetView extends ConsumerWidget {
  const MoneyBudgetView({super.key, required this.snap});

  final MoneySnapshot snap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hide = ref.watch(hideAmountsProvider).value ?? false;
    final wishes = (ref.watch(wishlistsProvider).value ?? const <Wishlist>[])
        .where((w) => !w.isFulfilled)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NetWorthCard(snap: snap, hide: hide),
        const SizedBox(height: AppSpace.lg),
        _BudgetCard(snap: snap, hide: hide),
        for (final w in wishes) ...[
          const SizedBox(height: AppSpace.lg),
          _TargetCard(wish: w, hide: hide),
        ],
        const SizedBox(height: AppSpace.md),
        Center(
          child: TextButton.icon(
            onPressed: () => WishlistFormSheet.open(context),
            icon: const Icon(Icons.add, size: 18),
            label: Text(context.l10n.targetAdd),
          ),
        ),
      ],
    );
  }
}

class _NetWorthCard extends StatelessWidget {
  const _NetWorthCard({required this.snap, required this.hide});

  final MoneySnapshot snap;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final month = snap.inMonth(toMonthKey(now)).toList();
    final delta =
        MoneySnapshot.sumOf(month, 'income') -
        MoneySnapshot.sumOf(month, 'expense');
    final net = snap.netWorth;
    final base = net - delta;
    final pct = base > 0 ? delta * 100 / base : null;
    final cashTotal = snap.totalBalance;
    final assets = [...snap.assets]
      ..sort((a, b) => assetKindOf(a).index.compareTo(assetKindOf(b).index));
    final positive = [
      (c.primary, cashTotal.clamp(0, 1 << 52)),
      for (final a in assets)
        if (assetKindOf(a) != AssetKind.debt)
          (assetKindColor(c, assetKindOf(a)), a.openingBalance.clamp(0, 1 << 52)),
    ];
    final sum = positive.fold<int>(0, (s, e) => s + e.$2);

    Widget row(Color dot, String label, int value, {VoidCallback? onTap}) {
      final debt = value < 0;
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyMedium?.copyWith(fontSize: AppFontSize.body),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Text(
                debt ? signedRupiah(value, hide: hide) : rupiah(value, hide: hide),
                style: t.bodyMedium?.copyWith(
                  fontSize: AppFontSize.body,
                  fontWeight: FontWeight.w600,
                  color: debt ? c.expense : c.ink,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.netWorth,
            style: t.bodySmall?.copyWith(color: c.muted, fontSize: AppFontSize.body),
          ),
          Row(
            children: [
              Flexible(
                child: FitText(
                  signedRupiah(net, hide: hide),
                  style: t.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 26,
                  ),
                ),
              ),
              if (pct != null && !hide && pct.abs() >= 0.1) ...[
                const SizedBox(width: AppSpace.sm),
                Pill(
                  '${NumberFormat('#0.0', context.localeTag).format(pct.abs())}%',
                  icon: pct >= 0
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  dense: true,
                  background: pct >= 0 ? c.primarySoft : c.dangerSoft,
                  foreground: pct >= 0 ? c.onPrimarySoft : c.onDangerSoft,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpace.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 10,
              child: sum <= 0
                  ? ColoredBox(color: c.track)
                  : Row(
                      children: [
                        for (final (i, (color, v)) in positive.indexed)
                          if (v > 0)
                            Expanded(
                              flex: (v * 1000 ~/ sum).clamp(1, 1000),
                              child: Container(
                                margin: EdgeInsets.only(
                                  left: i == 0 ? 0 : 2,
                                ),
                                color: color,
                              ),
                            ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          row(c.primary, l.netCashAccounts, cashTotal),
          for (final a in assets)
            row(
              assetKindColor(c, assetKindOf(a)),
              a.name,
              assetSignedValue(a),
              onTap: () => AssetFormSheet.open(context, existing: a),
            ),
          const SizedBox(height: AppSpace.xs),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => AssetFormSheet.open(context),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l.assetAdd),
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.snap, required this.hide});

  final MoneySnapshot snap;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final key = snap.periodKeyOf(now);
    final month = DateFormat(
      'MMMM',
      context.localeTag,
    ).format(parseLocalDate('$key-01'));
    final total = snap.totalBudget(key);
    final spent = MoneySnapshot.sumOf(snap.inPeriod(key), 'expense');
    final rows = [
      for (final cat in snap.allCategories)
        if (cat.kind == 'expense' && snap.budgetFor(cat.id, key) > 0)
          (cat, snap.spentIn(cat.id, key), snap.budgetFor(cat.id, key)),
    ];
    String short(int v) => hide ? '•••' : shortAmount(v);

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.budgetMonthTitle(month),
                  style: t.titleSmall?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => BudgetScreen.open(context),
                style: TextButton.styleFrom(foregroundColor: c.onPrimarySoft),
                child: Text(l.allowanceSet),
              ),
            ],
          ),
          if (total == 0)
            Text(
              l.budgetNoneYet,
              style: t.bodySmall?.copyWith(color: c.muted),
            )
          else ...[
            Text(
              l.budgetOfTotal(rupiah(spent, hide: hide), rupiah(total, hide: hide)),
              style: t.bodySmall?.copyWith(color: c.muted, fontSize: AppFontSize.body),
            ),
            const SizedBox(height: AppSpace.md),
            for (final (cat, used, limit) in rows) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      categoryLabel(l, cat),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodyMedium?.copyWith(
                        fontSize: AppFontSize.body,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  if (used > limit)
                    Text(
                      l.budgetOver(short(used - limit)),
                      style: t.bodySmall?.copyWith(
                        color: c.expense,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else if (limit - used <= limit ~/ 10)
                    Text(
                      l.budgetLeftShort(short(limit - used)),
                      style: t.bodySmall?.copyWith(
                        color: c.expense,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else
                    Text(
                      '${short(used)} / ${short(limit)}',
                      style: t.bodySmall?.copyWith(color: c.muted),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              ThinBar(
                value: used / limit,
                height: 6,
                color: used >= limit * 0.9 ? c.expense : c.primary,
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ],
        ],
      ),
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({required this.wish, required this.hide});

  final Wishlist wish;
  final bool hide;

  /// Minggu tersisa sampai tanggal target (atau perkiraan dari lama target).
  int _weeksLeft(DateTime now) {
    var end = wish.targetDate == null
        ? null
        : DateTime.tryParse(
            wish.targetDate!.length == 7
                ? '${wish.targetDate}-28'
                : wish.targetDate!,
          );
    end ??= DateTime(
      wish.createdAt.toLocal().year,
      wish.createdAt.toLocal().month + wish.targetMonths,
      wish.createdAt.toLocal().day,
    );
    return (end.difference(now).inDays / 7).ceil().clamp(1, 1000);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final ratio = wish.targetAmount <= 0
        ? 0.0
        : wish.savedAmount / wish.targetAmount;
    final left = (wish.targetAmount - wish.savedAmount).clamp(0, wish.targetAmount);
    final perWeek = left ~/ _weeksLeft(DateTime.now());
    String short(int v) => hide ? '•••' : 'Rp${shortAmount(v)}';
    return Material(
      color: c.primarySoft,
      borderRadius: BorderRadius.circular(AppCard.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppCard.radius),
        onTap: () => WishlistDepositSheet.open(context, wishlist: wish),
        onLongPress: () => WishlistFormSheet.open(context, existing: wish),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.targetLabel(wish.title),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleSmall?.copyWith(
                            color: c.onPrimarySoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpace.xxs),
                        Text(
                          left == 0
                              ? l.targetReached
                              : l.targetProgress(
                                  short(wish.savedAmount),
                                  short(wish.targetAmount),
                                  short(perWeek),
                                ),
                          style: t.bodySmall?.copyWith(color: c.onPrimarySoft),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Text(
                    '${(ratio * 100).clamp(0, 999).round()}%',
                    style: t.titleLarge?.copyWith(
                      color: c.onPrimarySoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              ThinBar(
                value: ratio,
                height: 8,
                background: c.surface.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
