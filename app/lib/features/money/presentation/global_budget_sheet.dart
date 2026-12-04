import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../../providers.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../domain/pay_cycle.dart';

/// Target budget mingguan dan bulanan, tanggal gajian, dan bantu hitung
/// 50/30/20. Gaji bersih hanya dipakai untuk menghitung, tidak disimpan.
class GlobalBudgetSheet extends ConsumerStatefulWidget {
  const GlobalBudgetSheet({super.key});

  static Future<void> open(BuildContext context) {
    return showAppSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const GlobalBudgetSheet(),
    );
  }

  @override
  ConsumerState<GlobalBudgetSheet> createState() => _GlobalBudgetSheetState();
}

class _GlobalBudgetSheetState extends ConsumerState<GlobalBudgetSheet> {
  final _weeklyController = TextEditingController();
  final _monthlyController = TextEditingController();
  final _salaryController = TextEditingController();
  late int _payday;
  bool _helper = false;

  @override
  void initState() {
    super.initState();
    final budget = ref.read(globalBudgetProvider);
    if (budget.weeklyLimit > 0) {
      _weeklyController.text = thousands(budget.weeklyLimit);
    }
    if (budget.monthlyLimit > 0) {
      _monthlyController.text = thousands(budget.monthlyLimit);
    }
    _payday = ref.read(paydayProvider).value ?? 1;
  }

  @override
  void dispose() {
    _weeklyController.dispose();
    _monthlyController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  void _shiftPayday(int delta) => setState(() {
    _payday = (_payday - 1 + delta) % 31 + 1;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final c = context.colors;
    final cycle = PayCycle(_payday);
    final start = cycle.startOf(DateTime.now());
    final salary = parseAmount(_salaryController.text);
    final spendable = salary * 8 ~/ 10;

    Widget splitRow(String label, int value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: t.bodySmall?.copyWith(color: c.muted)),
          ),
          const SizedBox(width: AppSpace.sm),
          Text(
            rupiah(value),
            style: t.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    return SheetScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: AppSpace.lg),
          Text(
            l.budgetTargetTitle,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(l.budgetSheetSub, style: t.bodySmall?.copyWith(color: c.muted)),
          const SizedBox(height: AppSpace.lg),
          TextField(
            controller: _weeklyController,
            keyboardType: TextInputType.number,
            inputFormatters: [ThousandsInputFormatter()],
            decoration: InputDecoration(
              labelText: l.targetWeekly,
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          TextField(
            controller: _monthlyController,
            keyboardType: TextInputType.number,
            inputFormatters: [ThousandsInputFormatter()],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l.targetMonthly,
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(l.payday, style: t.bodySmall?.copyWith(color: c.muted)),
          const SizedBox(height: AppSpace.xs),
          Row(
            children: [
              IconButton.filledTonal(
                tooltip: l.paydayEarlier,
                onPressed: () => _shiftPayday(-1),
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 56,
                child: Semantics(
                  liveRegion: true,
                  label: l.payday,
                  child: Text(
                    '$_payday',
                    textAlign: TextAlign.center,
                    style: t.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              IconButton.filledTonal(
                tooltip: l.paydayLater,
                onPressed: () => _shiftPayday(1),
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l.paydayThisCycle,
                      style: t.bodySmall?.copyWith(color: c.muted),
                    ),
                    FitText(
                      cycleRangeLabel(
                        start,
                        cycle.nextStart(start),
                        context.localeTag,
                      ),
                      alignment: Alignment.centerRight,
                      style: t.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Text(l.paydayNote, style: t.bodySmall?.copyWith(color: c.muted)),
          const SizedBox(height: AppSpace.md),
          Material(
            color: c.subtle,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              value: _helper,
              onChanged: (v) => setState(() => _helper = v),
              title: Text(
                l.splitHelper,
                style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(l.splitHelperSub),
            ),
          ),
          if (_helper) ...[
            const SizedBox(height: AppSpace.md),
            TextField(
              controller: _salaryController,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.salary,
                prefixText: 'Rp ',
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              decoration: BoxDecoration(
                color: c.subtle,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                children: [
                  splitRow(l.splitNeeds, salary ~/ 2),
                  splitRow(l.splitWants, salary * 3 ~/ 10),
                  splitRow(
                    l.splitSave,
                    salary - salary ~/ 2 - salary * 3 ~/ 10,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            FilledButton.tonal(
              onPressed: spendable <= 0
                  ? null
                  : () => setState(
                      () => _monthlyController.text = thousands(spendable),
                    ),
              child: Text(l.splitUse(rupiah(spendable))),
            ),
          ],
          const SizedBox(height: AppSpace.xl),
          FilledButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final weekly = parseAmount(_weeklyController.text);
    final monthly = parseAmount(_monthlyController.text);

    final settings = ref.read(settingsRepositoryProvider);
    await settings.set('budget_weekly_limit', weekly.toString());
    await settings.set('budget_monthly_limit', monthly.toString());
    await settings.set('payday', '$_payday');
    // Target harian sudah diganti jatah aman per hari.
    await settings.remove('budget_daily_limit');

    if (mounted) Navigator.pop(context);
  }
}
