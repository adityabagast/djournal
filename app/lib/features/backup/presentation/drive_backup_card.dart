import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/platform/platform_info.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../providers.dart';
import '../../account/presentation/account_card.dart';
import '../../account/presentation/account_screen.dart';
import '../data/backup_service.dart';
import '../data/excel_report.dart';
import '../domain/backup_period.dart';
import '../domain/media_files.dart';
import '../providers/drive_job_controller.dart';
import 'drive_job_sheet.dart';

/// "31 MB", "0,4 MB".
String formatMegabytes(int bytes, String locale) {
  final mb = bytes / (1024 * 1024);
  final digits = mb >= 10 || bytes == 0 ? '0' : '0.0';
  return '${NumberFormat(digits, locale).format(mb)} MB';
}

/// Kartu Google Drive di halaman Cadangan.
class DriveBackupCard extends ConsumerStatefulWidget {
  const DriveBackupCard({
    super.key,
    required this.period,
    required this.onPeriodChanged,
    required this.onPickRange,
  });

  final BackupPeriod period;
  final ValueChanged<BackupPeriod> onPeriodChanged;
  final VoidCallback onPickRange;

  @override
  ConsumerState<DriveBackupCard> createState() => _DriveBackupCardState();
}

class _DriveBackupCardState extends ConsumerState<DriveBackupCard> {
  /// Sedang menyiapkan Excel atau mencari cadangan.
  bool _busy = false;
  bool _finding = false;

  static String _stamp() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd-HHmm').format(now);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final drive = ref.watch(googleDriveProvider);

    return ServiceCard(
      title: 'Google Drive',
      tag: drive.isConnected
          ? l.googleDriveConnected
          : l.googleDriveNotConnected,
      tagOk: drive.isConnected,
      status: driveStatus(context, l, drive).text,
      children: drive.isConnected
          ? _connected(context, drive.lastFileUrl)
          : [
              FilledButton(
                onPressed: () => connectDrive(context, ref),
                child: Text(l.connect),
              ),
            ],
    );
  }

  List<Widget> _connected(BuildContext context, String? lastFileUrl) {
    final l = context.l10n;
    final colors = context.colors;
    final includeMedia = ref.watch(driveIncludeMediaProvider).value ?? true;
    final wifiOnly = ref.watch(driveWifiOnlyProvider).value ?? true;
    final media = ref.watch(localMediaProvider).value ?? const [];
    final settings = ref.read(settingsRepositoryProvider);
    final period = widget.period;
    final busy = _busy || ref.watch(googleDriveProvider).isUploading;

    return [
      Text(
        l.backupRangeHint,
        style: TextStyle(fontSize: AppFontSize.meta, color: colors.muted),
      ),
      const SizedBox(height: AppSpace.sm),
      Wrap(
        spacing: AppSpace.sm,
        runSpacing: AppSpace.xs,
        children: [
          for (final (label, selected, onTap) in [
            (
              l.rangeAll,
              period.type == BackupPeriodType.all,
              () => widget.onPeriodChanged(const BackupPeriod.all()),
            ),
            (
              l.rangeThisYear,
              period.type == BackupPeriodType.thisYear,
              () => widget.onPeriodChanged(BackupPeriod.thisYear()),
            ),
            (
              l.rangeThisMonth,
              period.type == BackupPeriodType.thisMonth,
              () => widget.onPeriodChanged(BackupPeriod.thisMonth()),
            ),
            (
              period.type == BackupPeriodType.custom
                  ? period.label(l)
                  : l.rangeCustom,
              period.type == BackupPeriodType.custom,
              widget.onPickRange,
            ),
          ])
            PeriodChip(label: label, selected: selected, onTap: onTap),
        ],
      ),
      const SizedBox(height: AppSpace.sm),
      _Option(
        title: l.driveIncludeMedia,
        subtitle: includeMedia
            ? l.driveIncludeMediaSub(
                media.where((m) => m.kind == MediaKind.photo).length,
                media.where((m) => m.kind == MediaKind.voice).length,
                formatMegabytes(
                  media.fold(0, (sum, m) => sum + m.size),
                  context.localeTag,
                ),
              )
            : l.driveIncludeMediaOff,
        value: includeMedia,
        onChanged: (v) => settings.set(driveIncludeMediaKey, v ? '1' : '0'),
      ),
      if (includeMedia && PlatformInfo.isAndroid)
        _Option(
          title: l.driveWifiOnly,
          subtitle: l.driveWifiOnlySub,
          value: wifiOnly,
          onChanged: (v) => settings.set(driveWifiOnlyKey, v ? '1' : '0'),
        ),
      const SizedBox(height: AppSpace.md),
      FilledButton(
        onPressed: busy
            ? null
            : () => _backup(includeMedia: includeMedia, wifiOnly: wifiOnly),
        child: Text(busy && !_finding ? l.backupNowLoading : l.backupNow),
      ),
      if (lastFileUrl != null) ...[
        const SizedBox(height: AppSpace.sm),
        OutlinedButton(
          onPressed: () =>
              ref.read(googleDriveProvider.notifier).openInSheets(),
          child: Text(l.openInSheets),
        ),
      ],
      const SizedBox(height: AppSpace.sm),
      OutlinedButton(
        onPressed: busy ? null : () => _restore(includeMedia),
        child: Text(_finding ? l.driveFinding : l.restoreFromDrive),
      ),
    ];
  }

  Future<void> _backup({
    required bool includeMedia,
    required bool wifiOnly,
  }) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final money = ref.read(moneySnapshotProvider).value;
    final entries = ref.read(journalEntriesProvider).value;
    if (money == null || entries == null) return;

    setState(() => _busy = true);
    try {
      // Data pemulihan selalu lengkap: Pulihkan memakai cadangan terbaru.
      // Pilihan periode hanya membatasi isi tabelnya.
      final rawJson = await BackupService(ref.read(databaseProvider))
          .exportJson();
      final bytes = buildExcelReport(
        l: l,
        money: money,
        entries: entries,
        now: DateTime.now(),
        period: widget.period,
        rawBackupJson: rawJson,
      );
      if (!mounted) return;
      final done = ref
          .read(driveJobProvider.notifier)
          .backup(
            bytes: bytes,
            fileName: 'Nyawtat_Cadangan_${_stamp()}.xlsx',
            records: summarizeBackup(rawJson).records,
            includeMedia: includeMedia,
            wifiOnly: wifiOnly,
          );
      await showDriveJobSheet(context);
      await done;
    } catch (e) {
      debugPrint('Backup to Drive error: ${e.runtimeType}');
      messenger.showSnackBar(SnackBar(content: Text(l.exportFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore(bool includeMedia) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final jobs = ref.read(driveJobProvider.notifier);

    setState(() => _busy = _finding = true);
    final RestorePlan plan;
    try {
      plan = await jobs.prepareRestore();
    } on DriveJobError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(driveErrorText(l, e))));
      return;
    } finally {
      if (mounted) setState(() => _busy = _finding = false);
    }

    if (!mounted) return;
    final ok = await showRestoreConfirmSheet(
      context,
      plan: plan,
      includeMedia: includeMedia,
    );
    if (ok != true || !mounted) return;
    final done = jobs.restore(plan, includeMedia: includeMedia);
    await showDriveJobSheet(context);
    await done;
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: AppFontSize.body,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: AppFontSize.caption,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip pilihan periode (kartu Drive dan ekspor lokal).
class PeriodChip extends StatelessWidget {
  const PeriodChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: selected ? colors.primary : colors.divider,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppFontSize.caption,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : colors.ink,
          ),
        ),
      ),
    );
  }
}
