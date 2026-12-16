import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/image_viewer.dart';
import '../domain/receipt_parser.dart';
import 'tx_note_widgets.dart';

/// Tombol "Scan struk" di form Catat transaksi.
class ReceiptScanCard extends StatelessWidget {
  const ReceiptScanCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Semantics(
      button: true,
      child: Material(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.document_scanner_outlined,
                    size: 20,
                    color: c.onPrimary,
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.receiptScan,
                        style: TextStyle(
                          fontSize: AppFontSize.bodyLg,
                          fontWeight: FontWeight.w600,
                          color: c.onPrimarySoft,
                        ),
                      ),
                      Text(
                        l.receiptScanSub,
                        style: TextStyle(
                          fontSize: AppFontSize.meta,
                          color: c.onPrimarySoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Icon(Icons.chevron_right, size: 20, color: c.onPrimarySoft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dompet pembayar belum pasti; [app] = aplikasi di struk, kalau dikenal.
class ReceiptWalletHint extends StatelessWidget {
  const ReceiptWalletHint({super.key, this.app});

  final String? app;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: c.warnSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: c.onWarnSoft),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              switch (app) {
                final app? => l.receiptWalletMissing(app),
                null => l.receiptPickWallet,
              },
              style: TextStyle(fontSize: AppFontSize.body, color: c.onWarnSoft),
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris foto struk yang mengisi form ini.
class ReceiptAttachedRow extends StatelessWidget {
  const ReceiptAttachedRow({
    super.key,
    required this.path,
    required this.onReplace,
  });

  final String path;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: c.subtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l.noteTxReceiptView,
            child: InkWell(
              onTap: () => openImageViewer(context, paths: [path]),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: ReceiptThumb(path: path, width: 44, height: 44),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.receiptAttached,
                  style: const TextStyle(
                    fontSize: AppFontSize.body,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l.receiptFilled,
                  style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onReplace,
            style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
            child: Text(l.receiptReplace),
          ),
        ],
      ),
    );
  }
}

/// Total di struk meragukan: minta user memilih atau mengeceknya.
class ReceiptTotalCheck extends StatelessWidget {
  const ReceiptTotalCheck({
    super.key,
    required this.choices,
    required this.amount,
    required this.onPick,
    required this.onRetake,
    required this.isNew,
  });

  final List<ReceiptTotal> choices;

  /// Nominal di form sekarang.
  final int amount;
  final ValueChanged<int> onPick;
  final VoidCallback onRetake;

  /// Transaksi baru yang belum disimpan.
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: c.warnSoft,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 20, color: c.onWarnSoft),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  choices.length > 1 ? l.receiptPickTotal : l.receiptCheckTotal,
                  style: TextStyle(
                    fontSize: AppFontSize.bodyLg,
                    fontWeight: FontWeight.w600,
                    color: c.onWarnSoft,
                  ),
                ),
              ),
            ],
          ),
          if (choices.length > 1) ...[
            const SizedBox(height: AppSpace.md),
            // Dua pilihan muat berdampingan; lebih dari itu ditumpuk.
            if (choices.length == 2)
              Row(
                children: [
                  Expanded(child: _choice(context, choices.first)),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(child: _choice(context, choices.last)),
                ],
              )
            else
              for (final t in choices)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm),
                  child: _choice(context, t),
                ),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  isNew ? l.receiptNotSaved : '',
                  style: TextStyle(
                    fontSize: AppFontSize.meta,
                    color: c.onWarnSoft,
                  ),
                ),
              ),
              TextButton(
                onPressed: onRetake,
                style: TextButton.styleFrom(
                  foregroundColor: c.onWarnSoft,
                  minimumSize: const Size(0, 44),
                ),
                child: Text(l.receiptRetake),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _choice(BuildContext context, ReceiptTotal t) {
    final c = context.colors;
    final selected = t.amount == amount;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: selected ? c.primary : c.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: () => onPick(t.amount),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FitText(
                  rupiah(t.amount),
                  style: const TextStyle(
                    fontSize: AppFontSize.bodyLg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  t.label ?? context.l10n.receiptComputed,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
