import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/format.dart';
import '../../../../core/theme.dart';
import '../../../../core/tokens.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../providers.dart';
import '../../../account/providers/account_controller.dart';
import '../../../journal/presentation/entry_form_screen.dart';
import '../../../journal/presentation/voice/voice_record_sheet.dart';
import '../../../money/domain/daily_allowance.dart';
import '../../../money/domain/global_budget.dart';
import '../../../money/domain/money_snapshot.dart';
import '../../../money/domain/quick_capture.dart';
import '../../../money/presentation/global_budget_sheet.dart';
import '../../../money/presentation/quick_capture_sheet.dart';
import '../../../money/presentation/tx_form_screen.dart';
import '../../../settings/presentation/settings_screen.dart';
import '../../domain/progress.dart';
import 'daily_allowance_card.dart';

/// Nama panggilan untuk sapaan: nama akun Google, atau bagian depan email.
String? greetingName(WidgetRef ref) {
  final drive = ref.watch(googleDriveProvider);
  final account = ref.watch(accountProvider);
  final full = drive.displayName?.trim();
  if (full != null && full.isNotEmpty) return full.split(' ').first;
  final email = drive.email ?? account.email;
  if (email == null) return null;
  final local = email.split('@').first.split(RegExp(r'[._\d]')).first;
  if (local.isEmpty) return null;
  return local[0].toUpperCase() + local.substring(1);
}

/// Kepala Beranda: tanggal, sapaan, chip streak, avatar ke Pengaturan.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final name = greetingName(ref);
    final streak = ref.watch(streakProvider);
    final greeting = switch (now.hour) {
      < 11 => l.greetingMorning,
      < 15 => l.greetingNoon,
      < 18 => l.greetingAfternoon,
      _ => l.greetingEvening,
    };
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FitText(
                DateFormat('EEEE, d MMMM', context.localeTag).format(now),
                style: t.bodySmall?.copyWith(
                  color: c.muted,
                  fontSize: AppFontSize.meta,
                ),
              ),
              FitText(
                name == null ? greeting : l.homeHello(name),
                style: t.headlineSmall?.copyWith(
                  fontSize: AppFontSize.display,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        Pill(
          l.streakDays(streak.currentStreak),
          icon: Icons.local_fire_department_rounded,
          background: c.flameSoft,
          foreground: c.flame,
          onTap: () => ref.read(shellTabProvider.notifier).go(AppTab.insight),
        ),
        if (!context.isWide) ...[
          const SizedBox(width: AppSpace.sm),
          Semantics(
            button: true,
            label: l.settings,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: c.primarySoft,
                child: name == null
                    ? Icon(Icons.person_outline, size: 20, color: c.onPrimarySoft)
                    : Text(
                        name.characters.first.toUpperCase(),
                        style: TextStyle(
                          color: c.onPrimarySoft,
                          fontWeight: FontWeight.w600,
                          fontSize: AppFontSize.bodyLg,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Kartu "Sisa aman hari ini": jatah harian dari target siklus gajian,
/// pengeluaran hari ini, dan pemakaian budget bulan ini.
class SafeSpendCard extends ConsumerWidget {
  const SafeSpendCard({
    super.key,
    required this.snapshot,
    required this.now,
    this.hide = false,
  });

  final MoneySnapshot snapshot;
  final DateTime now;
  final bool hide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final a = DailyAllowance.of(
      snapshot: snapshot,
      target: monthlyTarget(ref, snapshot, now),
      now: now,
    );
    final periodKey = snapshot.periodKeyOf(now);
    final monthOut = MoneySnapshot.sumOf(
      snapshot.inPeriod(periodKey),
      'expense',
    );
    final budget = a.hasTarget ? a.target : snapshot.totalBudget(periodKey);
    final todayOut = MoneySnapshot.sumOf(
      snapshot.onDate(toLocalDate(now)),
      'expense',
    );
    final month = DateFormat(
      'MMMM',
      context.localeTag,
    ).format(parseLocalDate('$periodKey-01'));
    final barColor = switch (a.level) {
      BudgetAlertLevel.safe => c.primary,
      BudgetAlertLevel.warning => c.warning,
      BudgetAlertLevel.danger => c.expense,
    };
    final over = a.leftToday < 0;

    String line() {
      if (!a.hasTarget) return l.allowanceEmpty;
      if (over) return l.homeOverToday(rupiah(-a.leftToday, hide: hide));
      if (a.isLastDay) return l.allowanceLastDay(rupiah(a.leftToday, hide: hide));
      return l.homeEnoughFor(
        rupiah((a.remaining - a.spentToday).clamp(0, a.remaining), hide: hide),
        a.daysLeft,
      );
    }

    Widget stat(String label, String value, Color color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FitText(
            label,
            style: t.bodySmall?.copyWith(color: c.muted, fontSize: AppFontSize.meta),
          ),
          const SizedBox(height: AppSpace.xxs),
          FitText(
            value,
            style: t.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: AppFontSize.bodyLg,
            ),
          ),
        ],
      ),
    );

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: InkWell(
        onTap: () {
          if (!a.hasTarget) {
            GlobalBudgetSheet.open(context);
            return;
          }
          ref.read(moneySegmentProvider.notifier).set(MoneySegment.budget);
          ref.read(shellTabProvider.notifier).go(AppTab.money);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.homeSafeToday,
                        style: t.bodySmall?.copyWith(
                          color: c.muted,
                          fontSize: AppFontSize.body,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xxs),
                      if (a.hasTarget)
                        FitText(
                          over
                              ? signedRupiah(a.leftToday, hide: hide)
                              : rupiah(a.leftToday, hide: hide),
                          style: t.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 32,
                            letterSpacing: -0.5,
                            color: over ? c.expense : c.ink,
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpace.xs),
                          child: FilledButton.tonal(
                            onPressed: () => GlobalBudgetSheet.open(context),
                            child: Text(l.homeSetTarget),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Mascot(
                  over ? MascotPose.sedih : MascotPose.koin,
                  size: 64,
                ),
              ],
            ),
            if (a.hasTarget) ...[
              const SizedBox(height: AppSpace.md),
              ThinBar(
                value: a.today <= 0 ? 0 : a.leftToday / a.today,
                color: barColor,
              ),
            ],
            const SizedBox(height: AppSpace.md),
            Text(
              line(),
              style: t.bodySmall?.copyWith(color: c.muted, fontSize: AppFontSize.meta),
            ),
            const SizedBox(height: AppSpace.md),
            Divider(height: 1, color: c.divider),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                stat(l.homeOutToday, rupiah(todayOut, hide: hide), c.expense),
                const SizedBox(width: AppSpace.md),
                stat(
                  l.homeBudgetMonth(month),
                  budget > 0
                      ? l.homeBudgetUsed((monthOut * 100 / budget).round())
                      : l.homeBudgetNone,
                  c.ink,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Kotak "Ketik cepat" + mic + scan, dan chip saran di bawahnya.
class QuickTypeBox extends ConsumerWidget {
  const QuickTypeBox({super.key, required this.snapshot, required this.now});

  final MoneySnapshot snapshot;
  final DateTime now;

  Future<void> _voice(BuildContext context) async {
    final rec = await VoiceRecordSheet.show(
      context,
      initialMode: VoiceRecordMode.textOnly,
    );
    final said = rec?.transcript.trim() ?? '';
    if (!context.mounted || said.isEmpty) return;
    await QuickCaptureSheet.open(context, text: said);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final suggestions = frequentExpenses(snapshot, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            side: BorderSide(color: c.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('homeQuickBox'),
            onTap: () => QuickCaptureSheet.open(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, AppSpace.sm, AppSpace.sm, AppSpace.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.homeQuickHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodyMedium?.copyWith(
                        color: c.muted,
                        fontSize: AppFontSize.bodyLg,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  RoundButton(
                    icon: Icons.mic_none_rounded,
                    tone: RoundTone.soft,
                    tooltip: l.recordVoice,
                    onPressed: () => _voice(context),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  RoundButton(
                    icon: Icons.document_scanner_outlined,
                    tone: RoundTone.soft,
                    tooltip: l.receiptScan,
                    onPressed: () => TxFormScreen.open(context, startScan: true),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: AppSpace.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                for (final s in suggestions) ...[
                  Pill(
                    '${s.note} ${shortAmount(s.amount)}',
                    onTap: () => QuickCaptureSheet.open(
                      context,
                      text: '${s.note.toLowerCase()} ${shortAmount(s.amount).replaceAll(' ', '')}',
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Kartu "Misi hari ini" dengan level dan XP.
class MissionsCard extends ConsumerWidget {
  const MissionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final p = ref.watch(progressProvider);
    if (p == null) return const SizedBox.shrink();

    Widget row(Mission m, String label, VoidCallback onTap) {
      final done = p.today.contains(m);
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: done ? c.primary : null,
                  shape: BoxShape.circle,
                  border: done ? null : Border.all(color: c.faint, width: 2),
                ),
                child: done
                    ? Icon(Icons.check_rounded, size: 14, color: c.onPrimary)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: t.bodyMedium?.copyWith(
                    fontSize: AppFontSize.body,
                    color: done ? c.muted : c.ink,
                    fontWeight: done ? FontWeight.w400 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Text(
                l.missionXp(missionXp[m]!),
                style: t.bodySmall?.copyWith(
                  color: c.muted,
                  fontSize: AppFontSize.caption,
                  fontWeight: FontWeight.w500,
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
          Row(
            children: [
              Expanded(
                child: Text(
                  l.missionsTitle,
                  style: t.titleSmall?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Pill(
                l.levelXp(p.level, p.xp),
                dense: true,
                background: c.warnSoft,
                foreground: c.onWarnSoft,
                onTap: () =>
                    ref.read(shellTabProvider.notifier).go(AppTab.insight),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          row(
            Mission.recordAll,
            l.missionRecordAll,
            () => QuickCaptureSheet.open(context),
          ),
          row(
            Mission.frugal,
            l.missionFrugal(rupiah(frugalLimit)),
            () => QuickCaptureSheet.open(context),
          ),
          row(
            Mission.journal,
            l.missionJournal,
            () => EntryFormScreen.open(context),
          ),
        ],
      ),
    );
  }
}
