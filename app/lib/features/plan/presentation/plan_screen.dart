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
import '../domain/daily_plan.dart';
import 'plan_add_sheet.dart';
import 'plan_widgets.dart';

/// Rencana harian: daftar hari ini dan besok, plus progres 7 hari.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key, this.tomorrow = false, this.now});

  final bool tomorrow;

  /// Untuk tes; bawaan jam sekarang.
  final DateTime? now;

  static Future<void> open(BuildContext context, {bool tomorrow = false}) =>
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => PlanScreen(tomorrow: tomorrow)));

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  late bool _tomorrow = widget.tomorrow;

  Future<void> _add(String today) async {
    final last = await PlanAddSheet.open(
      context,
      today: today,
      tomorrow: _tomorrow,
    );
    if (last != null && mounted) setState(() => _tomorrow = last);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final all = ref.watch(plansProvider).value ?? const <DailyPlan>[];
    final ignored = ref.watch(planIgnoredThroughProvider).value;
    final today = toLocalDate(widget.now ?? DateTime.now());
    final date = _tomorrow ? nextDay(today) : today;
    final plans = plansOn(all, date);
    final left = _tomorrow
        ? const <DailyPlan>[]
        : leftovers(all, today, ignoredThrough: ignored);

    return Scaffold(
      appBar: BackAppBar(title: l.planTitle),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.xs,
                AppSpace.lg,
                AppSpace.lg,
              ),
              children: [
                PillSegments<bool>(
                  values: const [false, true],
                  labels: [l.today, l.planTomorrow],
                  selected: _tomorrow,
                  onChanged: (v) => setState(() => _tomorrow = v),
                ),
                const SizedBox(height: AppSpace.md),
                _ProgressCard(
                  all: all,
                  plans: plans,
                  today: today,
                  tomorrow: _tomorrow,
                ),
                if (left.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.md),
                  _LeftoverStrip(plans: left, today: today),
                ],
                const SizedBox(height: AppSpace.md),
                AppCard(
                  child: plans.isEmpty
                      ? Text(
                          _tomorrow ? l.planEmptyTomorrow : l.planEmptyToday,
                          style: TextStyle(
                            fontSize: AppFontSize.body,
                            height: 1.5,
                            color: c.muted,
                          ),
                        )
                      : Column(
                          children: [
                            for (final p in plans)
                              PlanRow(
                                key: ValueKey(p.id),
                                plan: p,
                                checkable: !_tomorrow,
                                showDivider: false,
                                onMenu: () => PlanEditSheet.open(
                                  context,
                                  plan: p,
                                  today: today,
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.sm,
              AppSpace.lg,
              AppSpace.lg,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () => _add(today),
                child: FitText(
                  _tomorrow ? l.planAddTomorrow : l.planAddToday,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "3/5 selesai", bilah progres, dan lingkaran 7 hari terakhir.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.all,
    required this.plans,
    required this.today,
    required this.tomorrow,
  });

  final List<DailyPlan> all;
  final List<DailyPlan> plans;
  final String today;
  final bool tomorrow;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final p = PlanProgress.of(plans);
    final dayName = DateFormat('EEE', context.localeTag);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: FitText(
                  tomorrow
                      ? l.planCount(plans.length)
                      : l.planDoneCount(p.done, p.total),
                  style: TextStyle(
                    fontSize: AppFontSize.display,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
              ),
              if (!tomorrow) ...[
                const SizedBox(width: AppSpace.sm),
                Text(
                  l.planPercentShort(p.percent),
                  style: TextStyle(
                    fontSize: AppFontSize.body,
                    fontWeight: FontWeight.w500,
                    color: c.primary,
                  ),
                ),
              ],
            ],
          ),
          if (!tomorrow) ...[
            const SizedBox(height: AppSpace.md),
            ThinBar(value: p.total == 0 ? 0 : p.done / p.total),
          ],
          const SizedBox(height: AppSpace.lg),
          Semantics(
            label: l.planWeek,
            container: true,
            child: Row(
              children: [
                for (final d in lastSevenDays(today))
                  Expanded(
                    child: _DayDot(
                      label: dayName.format(parseLocalDate(d)),
                      progress: PlanProgress.of(plansOn(all, d)),
                      isToday: d == today,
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

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.label,
    required this.progress,
    required this.isToday,
  });

  final String label;
  final PlanProgress progress;
  final bool isToday;

  static const size = 34.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fill = progress.allDone
        ? c.primary
        : progress.done > 0 || isToday
        ? c.primarySoft
        : c.track;
    return Semantics(
      label: '$label, ${context.l10n.planPercent(progress.percent)}',
      excludeSemantics: true,
      child: Column(
        children: [
          AnimatedContainer(
            duration: AppMotion.short,
            curve: AppMotion.curve,
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: isToday ? Border.all(color: c.ink, width: 2) : null,
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
            child: FitText(
              label,
              alignment: Alignment.center,
              style: TextStyle(
                fontSize: AppFontSize.caption,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                color: isToday ? c.ink : c.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sisa rencana hari-hari lalu, dengan tombol pindahkan ke hari ini.
class _LeftoverStrip extends ConsumerWidget {
  const _LeftoverStrip({required this.plans, required this.today});

  final List<DailyPlan> plans;
  final String today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.sm,
        AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: c.warnSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l.planLeft(plans.length),
              style: TextStyle(
                fontSize: AppFontSize.body,
                height: 1.4,
                color: c.onWarnSoft,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Tooltip(
            message: l.planMoveToday,
            child: FilledButton(
              onPressed: () => ref.read(planRepositoryProvider).move([
                for (final p in plans) p.id,
              ], today),
              style: FilledButton.styleFrom(
                backgroundColor: c.surface,
                foregroundColor: c.ink,
                minimumSize: const Size(48, 44),
              ),
              child: Text(l.planMove),
            ),
          ),
        ],
      ),
    );
  }
}
