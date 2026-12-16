import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/mascot.dart';

enum ReceiptSource { camera, gallery, detach }

enum ReceiptSavedAction { edit, undo, another }

/// Pilih sumber struk. [canDetach]: transaksi sudah punya foto struk.
class ReceiptSourceSheet extends StatelessWidget {
  const ReceiptSourceSheet({super.key, this.canDetach = false});

  final bool canDetach;

  static Future<ReceiptSource?> show(
    BuildContext context, {
    bool canDetach = false,
  }) => _show(context, ReceiptSourceSheet(canDetach: canDetach));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return _Sheet(
      children: [
        _title(l.receiptScan),
        _sub(context, l.receiptOnDevice),
        const SizedBox(height: AppSpace.lg),
        _SourceTile(
          icon: Icons.photo_camera_outlined,
          title: l.receiptCamera,
          subtitle: l.receiptCameraSub,
          onTap: () => Navigator.pop(context, ReceiptSource.camera),
        ),
        const SizedBox(height: AppSpace.md),
        _SourceTile(
          icon: Icons.photo_outlined,
          title: l.receiptGallery,
          subtitle: l.receiptGallerySub,
          onTap: () => Navigator.pop(context, ReceiptSource.gallery),
        ),
        const SizedBox(height: AppSpace.lg),
        _note(context, l.receiptShareHint),
        const SizedBox(height: AppSpace.lg),
        if (canDetach) ...[
          TextButton(
            onPressed: () => Navigator.pop(context, ReceiptSource.detach),
            style: TextButton.styleFrom(
              foregroundColor: c.expense,
              minimumSize: const Size(0, 44),
            ),
            child: Text(l.receiptDetach),
          ),
          const SizedBox(height: AppSpace.sm),
        ],
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
      ],
    );
  }
}

/// Isi transaksi yang ditampilkan di sheet hasil scan.
typedef ReceiptSummary = ({
  int amount,
  String note,
  String? category,
  String wallet,
  DateTime occurredAt,
});

/// Transaksi sudah tersimpan otomatis. Hasil null = selesai.
class ReceiptSavedSheet extends StatelessWidget {
  const ReceiptSavedSheet({super.key, required this.summary, this.warning});

  final ReceiptSummary summary;

  /// Mis. budget kategorinya lewat.
  final String? warning;

  static Future<ReceiptSavedAction?> show(
    BuildContext context,
    ReceiptSummary summary, {
    String? warning,
  }) => _show(context, ReceiptSavedSheet(summary: summary, warning: warning));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return _Sheet(
      children: [
        _Heading(
          icon: Icons.check_rounded,
          background: c.primary,
          foreground: c.onPrimary,
          title: l.toastTxSaved,
          subtitle: l.receiptSavedSub,
        ),
        const SizedBox(height: AppSpace.lg),
        _SummaryCard(
          summary: summary,
          rows: [
            if (summary.category case final name?) (l.category, name),
            (l.wallet, summary.wallet),
            (l.time, _whenLabel(context, summary.occurredAt)),
            (l.receiptPhoto, l.receiptPhotoOn),
          ],
        ),
        if (warning case final text?) ...[
          const SizedBox(height: AppSpace.md),
          Text(
            text,
            style: TextStyle(fontSize: AppFontSize.body, color: c.warning),
          ),
        ],
        const SizedBox(height: AppSpace.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.pop(context, ReceiptSavedAction.edit),
                child: FitText(l.receiptEdit),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: FitText(l.receiptDone),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () =>
                    Navigator.pop(context, ReceiptSavedAction.undo),
                style: TextButton.styleFrom(
                  foregroundColor: c.expense,
                  minimumSize: const Size(0, 44),
                ),
                child: FitText(l.receiptUndo),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: TextButton(
                onPressed: () =>
                    Navigator.pop(context, ReceiptSavedAction.another),
                style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                child: FitText(l.receiptAnother),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Struk tidak terbaca. Hasil true = foto ulang, false = isi sendiri (foto
/// tetap dilampirkan), null = ditutup.
class ReceiptUnreadableSheet extends StatelessWidget {
  const ReceiptUnreadableSheet({super.key});

  static Future<bool?> show(BuildContext context) =>
      _show(context, const ReceiptUnreadableSheet());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _Sheet(
      children: [
        const Center(child: Mascot(MascotPose.mencari, size: 100)),
        const SizedBox(height: AppSpace.md),
        _title(l.receiptUnreadable, align: TextAlign.center),
        _sub(context, l.receiptUnreadableSub, align: TextAlign.center),
        const SizedBox(height: AppSpace.lg),
        for (final (icon, text) in [
          (Icons.light_mode_outlined, l.receiptTipLight),
          (Icons.receipt_long_outlined, l.receiptTipTotal),
          (Icons.crop_free_rounded, l.receiptTipLong),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: Row(
              children: [
                _IconDot(icon: icon, size: 36),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(fontSize: AppFontSize.body),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpace.xs),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.receiptRetake),
        ),
        const SizedBox(height: AppSpace.sm),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.receiptManual),
        ),
        const SizedBox(height: AppSpace.md),
        _note(context, l.receiptManualNote),
      ],
    );
  }
}

/// Struk yang sama sudah dicatat sebagai [existing]. Hasil true = tetap catat.
class ReceiptDuplicateSheet extends StatelessWidget {
  const ReceiptDuplicateSheet({super.key, required this.existing});

  final ReceiptSummary existing;

  static Future<bool?> show(BuildContext context, ReceiptSummary existing) =>
      _show(context, ReceiptDuplicateSheet(existing: existing));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return _Sheet(
      children: [
        _Heading(
          icon: Icons.warning_amber_rounded,
          background: c.warnSoft,
          foreground: c.onWarnSoft,
          title: l.receiptDuplicate,
          subtitle: l.receiptDuplicateSub,
        ),
        const SizedBox(height: AppSpace.lg),
        _SummaryCard(
          summary: existing,
          rows: [
            (l.wallet, existing.wallet),
            (l.time, _whenLabel(context, existing.occurredAt)),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.receiptDuplicateSkip),
        ),
        const SizedBox(height: AppSpace.sm),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.receiptDuplicateKeep),
        ),
      ],
    );
  }
}

// --- Bagian bersama ---

Future<T?> _show<T>(BuildContext context, Widget sheet) => showAppSheet<T>(
  context: context,
  isScrollControlled: true,
  builder: (_) => sheet,
);

class _Sheet extends StatelessWidget {
  const _Sheet({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SheetScroll(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetHandle(),
        const SizedBox(height: AppSpace.lg),
        ...children,
      ],
    ),
  );
}

Widget _title(String text, {TextAlign? align}) => Text(
  text,
  textAlign: align,
  style: const TextStyle(
    fontSize: AppFontSize.heading,
    fontWeight: FontWeight.w700,
  ),
);

Widget _sub(BuildContext context, String text, {TextAlign? align}) => Text(
  text,
  textAlign: align,
  style: TextStyle(fontSize: AppFontSize.body, color: context.colors.muted),
);

Widget _note(BuildContext context, String text) => Text(
  text,
  textAlign: TextAlign.center,
  style: TextStyle(fontSize: AppFontSize.meta, color: context.colors.muted),
);

String _whenLabel(BuildContext context, DateTime at) {
  final local = at.toLocal();
  final day = DateFormat('EEE, d MMM', context.localeTag).format(local);
  return '$day · ${hhmm(local)}';
}

class _Heading extends StatelessWidget {
  const _Heading({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _IconDot(
        icon: icon,
        size: 40,
        background: background,
        foreground: foreground,
      ),
      const SizedBox(width: AppSpace.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_title(title), _sub(context, subtitle)],
        ),
      ),
    ],
  );
}

class _IconDot extends StatelessWidget {
  const _IconDot({
    required this.icon,
    required this.size,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background ?? context.colors.primarySoft,
      shape: BoxShape.circle,
    ),
    child: Icon(
      icon,
      size: size / 2,
      color: foreground ?? context.colors.onPrimarySoft,
    ),
  );
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.subtle,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Row(
          children: [
            _IconDot(icon: icon, size: 40),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: AppFontSize.bodyLg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: AppFontSize.meta,
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary, required this.rows});

  final ReceiptSummary summary;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: c.subtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FitText(
            signedRupiah(-summary.amount),
            style: TextStyle(
              fontSize: AppFontSize.display,
              fontWeight: FontWeight.w700,
              color: c.expense,
            ),
          ),
          if (summary.note.isNotEmpty)
            Text(
              summary.note,
              style: const TextStyle(
                fontSize: AppFontSize.bodyLg,
                fontWeight: FontWeight.w500,
              ),
            ),
          const SizedBox(height: AppSpace.xs),
          for (final (i, (name, value)) in rows.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
              decoration: BoxDecoration(
                border: i == rows.length - 1
                    ? null
                    : Border(bottom: BorderSide(color: c.divider)),
              ),
              child: Row(
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: AppFontSize.body,
                      color: c.muted,
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: AppFontSize.body,
                        fontWeight: FontWeight.w500,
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
}
