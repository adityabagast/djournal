import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/mascot.dart';
import '../../../providers.dart';
import '../domain/money_snapshot.dart';
import 'categories_screen.dart';
import 'wallet_card_face.dart';
import 'wallet_form_sheet.dart';

/// Halaman "Kelola dompet": total saldo, dompet aktif (bisa diurutkan),
/// arsip, pintu ke Kelola kategori, dan tambah dompet.
class WalletsScreen extends ConsumerStatefulWidget {
  const WalletsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const WalletsScreen()));

  @override
  ConsumerState<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends ConsumerState<WalletsScreen> {
  bool _archiveOpen = false;

  /// Urutan setelah diseret, sampai database ikut berubah.
  List<String>? _pending;

  List<Wallet> _ordered(List<Wallet> wallets) {
    final pending = _pending;
    if (pending == null) return wallets;
    final ids = [for (final w in wallets) w.id];
    if (ids.join() == pending.join()) {
      _pending = null;
      return wallets;
    }
    if (ids.length != pending.length || !ids.every(pending.contains)) {
      _pending = null;
      return wallets;
    }
    final byId = {for (final w in wallets) w.id: w};
    return [for (final id in pending) byId[id]!];
  }

  void _reorder(List<Wallet> wallets, int from, int to) {
    final ids = [for (final w in wallets) w.id];
    final id = ids.removeAt(from);
    ids.insert(to, id);
    setState(() => _pending = ids);
    ref.read(moneyRepositoryProvider).reorderWallets(ids);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final snap = ref.watch(moneySnapshotProvider).value;
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;

    return Scaffold(
      appBar: BackAppBar(title: l.manageWallets),
      body: snap == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                AppSpace.xs,
                AppSpace.xl,
                AppSpace.xxxl,
              ),
              children: [
                Text(
                  l.walletsTotal(snap.wallets.length),
                  style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
                ),
                const SizedBox(height: AppSpace.xs),
                FitText(
                  signedRupiah(snap.totalBalance, hide: hideAmounts),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                if (snap.wallets.isNotEmpty)
                  _ActiveWallets(
                    wallets: _ordered(snap.wallets),
                    snapshot: snap,
                    onReorder: _reorder,
                  ),
                if (snap.archivedWallets.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.md),
                  _ArchiveBox(
                    open: _archiveOpen,
                    onToggle: () =>
                        setState(() => _archiveOpen = !_archiveOpen),
                    snapshot: snap,
                  ),
                ],
                const SizedBox(height: AppSpace.md),
                Material(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    onTap: () => CategoriesScreen.open(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.lg,
                        vertical: AppSpace.lg,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.manageCategories,
                              style: const TextStyle(
                                fontSize: AppFontSize.bodyLg,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Icon(Icons.chevron_right, color: c.muted),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                FilledButton(
                  onPressed: () => WalletFormSheet.open(context),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(l.addWallet),
                ),
              ],
            ),
    );
  }
}

int _txCount(MoneySnapshot snap, String walletId) => snap.transactions
    .where((t) => t.walletId == walletId || t.toWalletId == walletId)
    .length;

class _ActiveWallets extends StatelessWidget {
  const _ActiveWallets({
    required this.wallets,
    required this.snapshot,
    required this.onReorder,
  });

  final List<Wallet> wallets;
  final MoneySnapshot snapshot;
  final void Function(List<Wallet> wallets, int from, int to) onReorder;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: wallets.length,
        onReorderItem: (from, to) => onReorder(wallets, from, to),
        proxyDecorator: (child, _, _) => Material(
          color: c.surface,
          elevation: 4,
          shadowColor: c.shadow,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: child,
        ),
        itemBuilder: (context, i) => _WalletRow(
          key: ValueKey(wallets[i].id),
          index: i,
          wallet: wallets[i],
          snapshot: snapshot,
        ),
      ),
    );
  }
}

class _WalletRow extends ConsumerWidget {
  const _WalletRow({
    super.key,
    required this.index,
    required this.wallet,
    required this.snapshot,
  });

  final int index;
  final Wallet wallet;
  final MoneySnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;
    final balance = snapshot.balanceOf(wallet.id);

    return InkWell(
      onTap: () => WalletFormSheet.open(context, existing: wallet),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.xs,
          AppSpace.sm,
          AppSpace.lg,
          AppSpace.sm,
        ),
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: Tooltip(
                message: l.dragToReorder,
                child: SizedBox.square(
                  dimension: 44,
                  child: Icon(Icons.drag_handle, color: c.muted),
                ),
              ),
            ),
            WalletThumb(wallet: wallet),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    wallet.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: AppFontSize.bodyLg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${walletTypeLabel(l, wallet.type)} · '
                    '${l.walletTxCount(_txCount(snapshot, wallet.id))}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSize.meta,
                      color: c.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.34,
              ),
              child: FitText(
                signedRupiah(balance, hide: hideAmounts),
                alignment: Alignment.centerRight,
                style: TextStyle(
                  fontSize: AppFontSize.body,
                  fontWeight: FontWeight.w700,
                  color: balance < 0 ? c.expense : c.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kotak "Arsip (n)" yang bisa dibuka-tutup.
class _ArchiveBox extends StatelessWidget {
  const _ArchiveBox({
    required this.open,
    required this.onToggle,
    required this.snapshot,
  });

  final bool open;
  final VoidCallback onToggle;
  final MoneySnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final archived = snapshot.archivedWallets;
    return Material(
      color: c.subtle,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.lg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.archivedWalletsCard(archived.length),
                      style: TextStyle(
                        fontSize: AppFontSize.body,
                        color: c.muted,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: AppMotion.short,
                    curve: AppMotion.curve,
                    child: Icon(Icons.expand_more, color: c.muted),
                  ),
                ],
              ),
            ),
          ),
          if (open) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.xs,
              ),
              child: Text(
                l.archiveWalletHint,
                style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
              ),
            ),
            for (final w in archived)
              _ArchivedRow(wallet: w, snapshot: snapshot),
            const SizedBox(height: AppSpace.sm),
          ],
        ],
      ),
    );
  }
}

class _ArchivedRow extends ConsumerWidget {
  const _ArchivedRow({required this.wallet, required this.snapshot});

  final Wallet wallet;
  final MoneySnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final hideAmounts = ref.watch(hideAmountsProvider).value ?? false;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => WalletFormSheet.open(context, existing: wallet),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wallet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSize.bodyLg,
                        fontWeight: FontWeight.w600,
                        color: c.muted,
                      ),
                    ),
                    Text(
                      l.archivedWalletLine(
                        _txCount(snapshot, wallet.id),
                        signedRupiah(
                          snapshot.balanceOf(wallet.id),
                          hide: hideAmounts,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: AppFontSize.meta,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          OutlinedButton(
            onPressed: () async {
              await ref
                  .read(moneyRepositoryProvider)
                  .setWalletArchived(wallet.id, false);
              if (context.mounted) {
                showMascotSnackBar(
                  context,
                  MascotPose.senang,
                  l.toastWalletUnarchived,
                );
              }
            },
            style: OutlinedButton.styleFrom(backgroundColor: c.surface),
            child: Text(l.unarchiveShort),
          ),
        ],
      ),
    );
  }
}
