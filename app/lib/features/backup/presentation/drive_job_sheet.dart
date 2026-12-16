import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/media_files.dart';
import '../providers/drive_job_controller.dart';

String driveErrorText(AppLocalizations l, DriveJobError error) =>
    switch (error) {
      DriveJobError.offline => l.driveErrorOffline,
      DriveJobError.quota => l.driveErrorQuota,
      DriveJobError.noBackup => l.driveErrorNoBackup,
      DriveJobError.signIn => l.driveErrorSignIn,
      DriveJobError.invalid => l.importInvalid,
      DriveJobError.other => l.driveErrorOther,
    };

/// Progres cadangan / pemulihan. Tidak bisa ditutup selama berjalan, kecuali
/// lewat Batalkan.
Future<void> showDriveJobSheet(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  isDismissible: false,
  builder: (_) => const DriveJobSheet(),
);

Future<bool?> showRestoreConfirmSheet(
  BuildContext context, {
  required RestorePlan plan,
  required bool includeMedia,
}) => showAppSheet<bool>(
  context: context,
  isScrollControlled: true,
  builder: (_) => RestoreConfirmSheet(plan: plan, includeMedia: includeMedia),
);

class _SheetBody extends StatelessWidget {
  const _SheetBody({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SheetScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: AppSpace.lg),
          Text(
            title,
            style: const TextStyle(
              fontSize: AppFontSize.title,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: AppFontSize.meta,
                color: context.colors.muted,
              ),
            ),
          ],
          const SizedBox(height: AppSpace.lg),
          ...children,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.faint = false});

  final String label;
  final String value;
  final bool faint;

  @override
  Widget build(BuildContext context) {
    final color = faint ? context.colors.muted : context.colors.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: AppFontSize.body, color: color),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Text(
            value,
            style: TextStyle(
              fontSize: AppFontSize.body,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class RestoreConfirmSheet extends StatelessWidget {
  const RestoreConfirmSheet({
    super.key,
    required this.plan,
    required this.includeMedia,
  });

  final RestorePlan plan;
  final bool includeMedia;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final at = plan.createdAt;
    String count(MediaKind kind) => includeMedia
        ? '${plan.media.where((m) => m.kind == kind).length}'
        : l.driveSkipped;

    return _SheetBody(
      title: l.restoreFromDrive,
      subtitle: at == null
          ? ''
          : l.driveLatestBackup(
              DateFormat('d MMM yyyy, HH:mm', context.localeTag).format(at),
            ),
      children: [
        _Row(l.driveStepData, '${plan.records}'),
        _Row(l.driveStepPhotos, count(MediaKind.photo)),
        _Row(l.driveStepVoices, count(MediaKind.voice)),
        const SizedBox(height: AppSpace.sm),
        Text(
          l.restoreFromDriveConfirm,
          style: TextStyle(
            fontSize: AppFontSize.meta,
            color: context.colors.muted,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.importAction),
        ),
        const SizedBox(height: AppSpace.sm),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.cancel),
        ),
      ],
    );
  }
}

class DriveJobSheet extends ConsumerWidget {
  const DriveJobSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(driveJobProvider);
    // Dibatalkan: sheet sedang ditutup.
    if (job == null) return const SizedBox.shrink();

    final running = job.phase == DriveJobPhase.running;
    return PopScope(
      canPop: !running,
      child: switch (job.phase) {
        DriveJobPhase.running => _running(context, ref, job),
        DriveJobPhase.done => _done(context, job),
        DriveJobPhase.failed => _failed(context, job),
      },
    );
  }

  Widget _running(BuildContext context, WidgetRef ref, DriveJob job) {
    final l = context.l10n;

    Widget step(String label, int done, int total, {required bool active}) {
      final complete = job.dataDone && total > 0 && done >= total;
      return _Row(
        label,
        complete
            ? l.driveStepDone
            : active
            ? '$done / $total'
            : l.driveStepWaiting,
        faint: !complete && !active,
      );
    }

    return _SheetBody(
      title: job.kind == DriveJobKind.backup
          ? l.driveBackingUp
          : l.driveRestoring,
      subtitle: l.driveKeepOpen,
      children: [
        LinearProgressIndicator(
          value: job.progress,
          minHeight: AppSpace.sm,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        const SizedBox(height: AppSpace.md),
        _Row(
          l.driveStepData,
          job.dataDone ? l.driveStepDone : l.driveStepWorking,
        ),
        if (job.photoTotal > 0)
          step(
            l.driveStepPhotos,
            job.photos,
            job.photoTotal,
            active: job.dataDone,
          ),
        if (job.voiceTotal > 0)
          step(
            l.driveStepVoices,
            job.voices,
            job.voiceTotal,
            active: job.dataDone && job.photos >= job.photoTotal,
          ),
        const SizedBox(height: AppSpace.lg),
        OutlinedButton(
          onPressed: () {
            ref.read(driveJobProvider.notifier).cancel();
            Navigator.pop(context);
          },
          child: Text(l.driveCancel),
        ),
      ],
    );
  }

  Widget _done(BuildContext context, DriveJob job) {
    final l = context.l10n;
    final backup = job.kind == DriveJobKind.backup;
    final message = backup
        ? job.waitingWifi
              ? l.driveWaitingWifi
              : job.includeMedia
              ? l.driveBackupDoneMedia(job.records, job.photos, job.voices)
              : l.driveBackupDoneData(job.records)
        : job.includeMedia
        // Yang hilang tidak dihitung sebagai "kembali".
        ? l.driveRestoreDoneMedia(
            job.records,
            job.photos + job.voices - job.missing,
          )
        : l.driveRestoreDoneData(job.records);

    return _SheetBody(
      title: backup ? l.driveBackupDoneTitle : l.driveRestoreDoneTitle,
      subtitle: backup ? l.driveSavedWhere : '',
      children: [
        Text(message, style: const TextStyle(fontSize: AppFontSize.body)),
        if (job.missing > 0) ...[
          const SizedBox(height: AppSpace.md),
          _Warning(l.driveMissingFiles(job.missing)),
        ],
        const SizedBox(height: AppSpace.lg),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.driveStepDone),
        ),
      ],
    );
  }

  Widget _failed(BuildContext context, DriveJob job) {
    final l = context.l10n;
    return _SheetBody(
      title: l.driveFailedTitle,
      subtitle: job.kind == DriveJobKind.backup && job.dataDone
          ? l.driveDataSaved
          : '',
      children: [
        _Warning(driveErrorText(l, job.error ?? DriveJobError.other)),
        const SizedBox(height: AppSpace.lg),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.driveStepDone),
        ),
      ],
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: c.warnSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: AppFontSize.meta, color: c.warning),
      ),
    );
  }
}
