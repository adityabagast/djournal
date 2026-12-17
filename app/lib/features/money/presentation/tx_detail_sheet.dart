import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/image_viewer.dart';
import '../../../providers.dart';
import '../../journal/domain/tx_links.dart';
import '../../journal/presentation/entry_form_screen.dart';
import '../../journal/presentation/entry_rows.dart';
import '../domain/wallet_cover.dart';
import 'money_widgets.dart';
import 'tx_form_screen.dart';

/// Detail transaksi (R.14): nominal, rincian, catatan jurnal yang
/// menyebutnya, lalu Ubah / Catat lagi / Hapus.
class TxDetailSheet extends ConsumerWidget {
  const TxDetailSheet({super.key, required this.txId});

  final String txId;

  static Future<void> open(BuildContext context, MoneyTx tx) =>
      showAppSheet<void>(
        context: context,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 560),
        builder: (_) => TxDetailSheet(txId: tx.id),
      );

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteTxConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: context.colors.expense,
            ),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(moneyRepositoryProvider).deleteTransaction(txId);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final snap = ref.watch(moneySnapshotProvider).value;
    final hide = ref.watch(hideAmountsProvider).value ?? false;
    final tx = snap?.transactions.where((x) => x.id == txId).firstOrNull;
    if (snap == null || tx == null) {
      return const SizedBox(height: 120);
    }
    final category = snap.categoryById[tx.categoryId];
    final wallet = snap.walletById[tx.walletId];
    final to = snap.walletById[tx.toWalletId];
    final isTransfer = tx.type == 'transfer';
    final title = (tx.note?.trim().isNotEmpty ?? false)
        ? tx.note!.trim()
        : (category == null ? l.transfer : categoryLabel(l, category));
    final meta = isTransfer
        ? '${wallet?.name ?? ''} → ${to?.name ?? ''}'
        : '${wallet?.name ?? ''} · ${category == null ? '' : categoryLabel(l, category)}';
    final (typeLabel, fg, bg) = switch (tx.type) {
      'income' => (l.segIn, c.income, c.primarySoft),
      'expense' => (l.segOut, c.expense, c.dangerSoft),
      _ => (l.segMove, c.ink, c.track),
    };
    final amount = switch (tx.type) {
      'income' => signedRupiah(tx.amount, hide: hide, explicitPlus: true),
      'expense' => signedRupiah(-tx.amount, hide: hide),
      _ => rupiah(tx.amount, hide: hide),
    };
    final when = tx.occurredAt.toLocal();
    final entries = ref.watch(journalEntriesProvider).value ?? const [];
    final linked = entriesForTx(entries, tx);

    Widget detail(String label, Widget value, {VoidCallback? onTap}) =>
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.md,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(
                    label,
                    style: t.bodySmall?.copyWith(
                      color: c.muted,
                      fontSize: AppFontSize.body,
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: value,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: AppSpace.xs),
                  Icon(Icons.chevron_right_rounded, size: 18, color: c.faint),
                ],
              ],
            ),
          ),
        );
    Text valueText(String s) => Text(
      s,
      textAlign: TextAlign.end,
      style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
    );
    Widget walletValue(Wallet? w) {
      if (w == null) return valueText('—');
      final cover = WalletCover.parse(w.color, w.type);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: Color(cover.colors.first),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Flexible(child: valueText(w.name)),
        ],
      );
    }

    return SafeArea(
      child: SheetScroll(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xl,
            0,
            AppSpace.xl,
            AppSpace.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              const SizedBox(height: AppSpace.sm),
              Row(
                children: [
                  isTransfer
                      ? const TransferBadge(size: 44)
                      : CategoryBadge(category: category, size: 44),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Pill(typeLabel, dense: true, background: bg, foreground: fg),
                ],
              ),
              const SizedBox(height: AppSpace.lg),
              FitText(
                amount,
                style: t.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 32,
                  color: isTransfer ? c.ink : fg,
                ),
              ),
              Text(
                '${DateFormat('EEEE, d MMMM y', context.localeTag).format(when)} · ${hhmm(when)}',
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
              const SizedBox(height: AppSpace.lg),
              FutureBuilder(
                future: ref
                    .read(attachmentRepositoryProvider)
                    .getAttachmentForTx(tx.id),
                builder: (context, snapshot) {
                  final photo = snapshot.data?.localPath;
                  return RowsCard(
                    children: [
                      if (isTransfer) ...[
                        detail(l.transferFrom, walletValue(wallet)),
                        detail(l.transferTo, walletValue(to)),
                      ] else ...[
                        detail(l.wallet, walletValue(wallet)),
                        detail(
                          l.category,
                          valueText(
                            category == null
                                ? '—'
                                : categoryPath(l, snap, category),
                          ),
                        ),
                      ],
                      if (tx.note?.trim().isNotEmpty ?? false)
                        detail(l.note, valueText(tx.note!.trim())),
                      if (photo != null)
                        detail(
                          l.txReceipt,
                          valueText(l.txPhotoCount(1)),
                          onTap: () =>
                              openImageViewer(context, paths: [photo]),
                        ),
                    ],
                  );
                },
              ),
              for (final e in linked.take(2)) ...[
                const SizedBox(height: AppSpace.md),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      EntryFormScreen.open(context, existing: e);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      child: Row(
                        children: [
                          SoftIcon(Icons.menu_book_outlined, size: 36),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.entryTime == null
                                      ? l.txLinkedNote
                                      : '${l.txLinkedNote} · ${e.entryTime!.replaceAll(':', '.')}',
                                  style: t.bodySmall?.copyWith(color: c.muted),
                                ),
                                Text(
                                  headlineTitle(context, e, headlineOf(e)),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: journalStyle(context, size: 13),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: c.faint),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      key: const Key('txDetailEdit'),
                      onPressed: () {
                        Navigator.pop(context);
                        TxFormScreen.open(context, existing: tx);
                      },
                      child: Text(l.receiptEdit),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        TxFormScreen.open(context, repeatOf: tx);
                      },
                      child: Text(l.txRepeat),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              Center(
                child: TextButton(
                  onPressed: () => _delete(context, ref),
                  style: TextButton.styleFrom(foregroundColor: c.expense),
                  child: Text(l.txDelete),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
