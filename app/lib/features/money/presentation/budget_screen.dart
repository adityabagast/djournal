import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/database/app_database.dart';
import '../domain/money_snapshot.dart';
import '../../../providers.dart';
import '../../../core/widgets/common.dart';
import 'money_widgets.dart';
import '../../../core/tokens.dart';

/// Atur budget bulanan per kategori pengeluaran.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const BudgetScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final snap = ref.watch(moneySnapshotProvider).value;
    final now = DateTime.now();
    final monthKey = snap?.periodKeyOf(now) ?? toMonthKey(now);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.budget,
          style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: snap == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.sm, AppSpace.xl, AppSpace.xxxl),
              children: [
                Text(
                  l.budgetSubtitle,
                  style: t.bodyMedium?.copyWith(color: context.colors.muted),
                ),
                if (!snap.cycle.isCalendar)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xs),
                    child: Text(
                      l.payCycleLine(
                        cycleRangeLabel(
                          snap.cycle.startOf(now),
                          snap.cycle.nextStart(snap.cycle.startOf(now)),
                          context.localeTag,
                        ),
                      ),
                      style: t.bodySmall?.copyWith(color: context.colors.muted),
                    ),
                  ),
                const SizedBox(height: AppSpace.md),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.lg,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.budgetTotal,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        rupiah(snap.totalBudget(monthKey)),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.xs,
                  ),
                  child: Column(
                    children: [
                      for (final c in snap.categories.where(
                        (c) => c.kind == 'expense',
                      ))
                        InkWell(
                          onTap: () => _edit(context, ref, c, snap, monthKey),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                            child: BudgetRow(
                              category: c,
                              spent: snap.spentIn(c.id, monthKey),
                              budget: snap.budgetFor(c.id, monthKey),
                              trailing: Icon(
                                Icons.chevron_right,
                                size: 20,
                                color: context.colors.muted,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Category category,
    MoneySnapshot snap,
    String monthKey,
  ) async {
    final l = context.l10n;
    final current = snap.budgetFor(category.id, monthKey);
    final controller = TextEditingController(
      text: current > 0 ? thousands(current) : '',
    );
    final monthName = DateFormat(
      'MMMM y',
      context.localeTag,
    ).format(DateTime.now());

    final amount = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(categoryLabel(l, category)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              decoration: InputDecoration(
                labelText: l.budgetLimit,
                hintText: l.budgetHint,
                prefixText: 'Rp ',
              ),
              onSubmitted: (v) => Navigator.pop(ctx, parseAmount(v)),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              l.budgetAppliesFrom(monthName),
              style: TextStyle(fontSize: AppFontSize.meta, color: context.colors.muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, parseAmount(controller.text)),
            child: Text(l.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (amount == null || amount == current) return;
    await ref
        .read(moneyRepositoryProvider)
        .setBudget(
          categoryId: category.id,
          startMonth: monthKey,
          amount: amount,
        );
  }
}

/// Nama kategori, "terpakai / budget", progress bar, dan catatan status.
/// Dipakai di layar Budget dan Laporan.
class BudgetRow extends ConsumerWidget {
  const BudgetRow({
    super.key,
    required this.category,
    required this.spent,
    required this.budget,
    this.trailing,
  });

  final Category category;
  final int spent;
  final int budget;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;
    final hasBudget = budget > 0;
    final over = hasBudget && spent > budget;
    final pct = hasBudget ? (spent * 100 / budget).round() : 0;
    final catColor = context.colors.fg(hexColor(category.color));

    final note = over
        ? l.overBudget(rupiah(spent - budget, hide: hideAmounts))
        : (hasBudget ? l.budgetUsedPct(pct) : l.noBudget);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Nominal turun ke baris kedua kalau tidak muat.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpace.sm,
                children: [
                  Text(
                    categoryLabel(l, category),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    hasBudget
                        ? '${rupiah(spent, hide: hideAmounts)} / ${rupiah(budget, hide: hideAmounts)}'
                        : rupiah(spent, hide: hideAmounts),
                    style: TextStyle(fontSize: AppFontSize.body, color: context.colors.muted),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                child: AnimatedProgressBar(
                  value: hasBudget
                      ? (spent / budget).clamp(0, 1).toDouble()
                      : (spent > 0 ? 1 : 0),
                  minHeight: 8,
                  backgroundColor: context.colors.track,
                  color: over ? context.colors.expense : catColor,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                note,
                style: TextStyle(
                  fontSize: AppFontSize.meta,
                  color: over ? context.colors.expense : context.colors.muted,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: AppSpace.sm), trailing!],
      ],
    );
  }
}
