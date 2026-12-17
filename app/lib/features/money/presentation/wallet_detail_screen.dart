import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/mascot.dart';
import '../../../providers.dart';
import 'money_widgets.dart';
import 'tx_detail_sheet.dart';
import 'tx_form_screen.dart';
import 'wallet_card_face.dart';
import 'wallet_cover_screen.dart';
import 'wallet_form_sheet.dart';

/// Detail satu dompet (R.29): kartu besar, aksi, transaksi terakhir.
class WalletDetailScreen extends ConsumerWidget {
  const WalletDetailScreen({super.key, required this.walletId});

  final String walletId;

  static Future<void> open(BuildContext context, String walletId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => WalletDetailScreen(walletId: walletId),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final snap = ref.watch(moneySnapshotProvider).value;
    final wallet = snap?.walletById[walletId];
    if (snap == null || wallet == null) {
      return Scaffold(appBar: AppBar());
    }
    final txs = snap.transactions
        .where((t) => t.walletId == walletId || t.toWalletId == walletId)
        .take(30)
        .toList();
    final softButton = FilledButton.styleFrom(
      backgroundColor: context.colors.primarySoft,
      foregroundColor: context.colors.onPrimarySoft,
    );
    return Scaffold(
      appBar: AppBar(title: Text(wallet.name)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.sm,
          AppSpace.xl,
          AppSpace.xl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: AspectRatio(
                aspectRatio: walletCardAspect,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: walletSmallShadow,
                  ),
                  child: WalletCard(
                    wallet: wallet,
                    balance: snap.balanceOf(wallet.id),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const Key('walletDetailRecord'),
                  onPressed: () =>
                      TxFormScreen.open(context, initialWalletId: wallet.id),
                  child: FitText(l.calRecord),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: FilledButton(
                  style: softButton,
                  onPressed: () => WalletCoverScreen.open(context, wallet),
                  child: FitText(l.walletLook),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: FilledButton(
                  style: softButton,
                  onPressed: () =>
                      WalletFormSheet.open(context, existing: wallet),
                  child: FitText(l.receiptEdit),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          CapsLabel(l.recentTransactions),
          const SizedBox(height: AppSpace.sm),
          if (txs.isEmpty)
            MascotEmpty(
              pose: MascotPose.koin,
              tint: MascotTint.lemon,
              title: l.mascotTxEmptyTitle,
              message: l.mascotTxEmptyBody,
              size: 120,
            )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.xs,
              ),
              child: Column(
                children: [
                  for (final (i, tx) in txs.indexed)
                    TxRow(
                      tx: tx,
                      snapshot: snap,
                      showDivider: i < txs.length - 1,
                      onTap: () => TxDetailSheet.open(context, tx),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
