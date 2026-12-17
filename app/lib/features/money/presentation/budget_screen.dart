import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/database/app_database.dart';
import '../domain/money_snapshot.dart';
import '../../../providers.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../domain/money_calendar.dart';
import 'money_widgets.dart';
import '../../../core/tokens.dart';

/// Anggaran bulanan per kategori pengeluaran, bisa dilihat per bulan.
class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key, this.now});

  /// Untuk tes; bawaan jam sekarang.
  final DateTime? now;

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const BudgetScreen()));

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  /// Kunci periode yang dilihat; null = periode berjalan.
  String? _key;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final snap = ref.watch(moneySnapshotProvider).value;
    final hide = ref.watch(hideAmountsProvider).value ?? false;
    final now = widget.now ?? DateTime.now();

    if (snap == null) {
      return Scaffold(
        appBar: BackAppBar(title: l.budgetTab),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // 12 periode terakhir, terbaru dulu.
    final keys = <String>[];
    for (var i = 0; keys.length < 12 && i < 24; i++) {
      final k = snap.periodKeyOf(
        DateTime(now.year, now.month - i, now.day.clamp(1, 28)),
      );
      if (!keys.contains(k)) keys.add(k);
    }
    final key = _key ?? keys.first;
    String monthName(String k, {bool year = false}) => DateFormat(
      year ? 'MMMM y' : 'MMMM',
      context.localeTag,
    ).format(parseLocalDate('$k-01'));
    String short(int v) => hide ? '•••' : shortAmount(v);

    final total = snap.totalBudget(key);
    final cats = snap.categories.where((x) => x.kind == 'expense').toList();
    final spentTotal = [
      for (final cat in cats)
        if (snap.budgetFor(cat.id, key) > 0) snap.spentIn(cat.id, key),
    ].fold(0, (a, b) => a + b);
    final pct = total == 0 ? 0 : (spentTotal * 100 / total).round();

    return Scaffold(
      appBar: BackAppBar(
        title: l.budgetTab,
        actions: [
          PopupMenuButton<String>(
            tooltip: l.chooseMonth,
            initialValue: key,
            onSelected: (k) => setState(() => _key = k),
            itemBuilder: (_) => [
              for (final k in keys)
                PopupMenuItem(value: k, child: Text(monthName(k, year: true))),
            ],
            child: DropPill(monthName(key)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.xs,
          AppSpace.lg,
          AppSpace.xxxl,
        ),
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.budgetTotalTitle,
                  style: TextStyle(fontSize: AppFontSize.body, color: c.muted),
                ),
                const SizedBox(height: AppSpace.xs),
                FitText(
                  rupiah(total, hide: hide),
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                if (total > 0) ...[
                  const SizedBox(height: AppSpace.md),
                  ThinBar(
                    value: spentTotal / total,
                    color: spentTotal > total ? c.expense : c.primary,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    l.budgetSpentPct(rupiah(spentTotal, hide: hide), pct),
                    style: TextStyle(
                      fontSize: AppFontSize.meta,
                      color: c.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          CapsLabel(l.perCategory),
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.xs,
            ),
            child: Column(
              children: [
                for (final cat in cats)
                  _CategoryBudgetRow(
                    category: cat,
                    spent: snap.spentIn(cat.id, key),
                    budget: snap.budgetFor(cat.id, key),
                    short: short,
                    onTap: () => _edit(context, ref, cat, snap, key),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            l.budgetAppliesFrom(monthName(key, year: true)),
            style: TextStyle(
              fontSize: AppFontSize.body,
              height: 1.5,
              color: c.muted,
            ),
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
                style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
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
    ).format(parseLocalDate('$monthKey-01'));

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
              style: TextStyle(
                fontSize: AppFontSize.meta,
                color: context.colors.muted,
              ),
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

/// Satu kategori: nama, "terpakai / batas" (atau "Lewat …"/"Atur"), bilah.
class _CategoryBudgetRow extends StatelessWidget {
  const _CategoryBudgetRow({
    required this.category,
    required this.spent,
    required this.budget,
    required this.short,
    required this.onTap,
  });

  final Category category;
  final int spent;
  final int budget;
  final String Function(int) short;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final hasBudget = budget > 0;
    final over = hasBudget && spent > budget;
    final (text, color, weight) = !hasBudget
        ? (l.allowanceSet, c.primary, FontWeight.w700)
        : over
        ? (
            l.budgetOver('Rp${short(spent - budget)}'),
            c.expense,
            FontWeight.w600,
          )
        : ('${short(spent)} / ${short(budget)}', c.muted, FontWeight.w400);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
        child: Row(
          children: [
            CategoryBadge(category: category, size: 36),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FitText(
                          categoryLabel(l, category),
                          style: TextStyle(
                            fontSize: AppFontSize.bodyLg,
                            fontWeight: FontWeight.w500,
                            color: c.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Text(
                        text,
                        style: TextStyle(
                          fontSize: AppFontSize.body,
                          fontWeight: weight,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  if (hasBudget) ...[
                    const SizedBox(height: AppSpace.sm),
                    ThinBar(
                      value: spent / budget,
                      height: 6,
                      color: over ? c.expense : c.primary,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
