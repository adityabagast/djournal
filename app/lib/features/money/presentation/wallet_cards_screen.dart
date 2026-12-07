import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../providers.dart';
import '../domain/money_snapshot.dart';
import 'money_widgets.dart';
import 'tx_form_screen.dart';
import 'wallet_card_face.dart';
import 'wallet_cover_screen.dart';
import 'wallet_form_sheet.dart';
import 'wallets_screen.dart';

/// Dompet bergaya kartu (artboard 5.4): kartu bertumpuk; ketuk kartu untuk
/// menaikkannya dan membuka aktivitas dompet itu.
class WalletCardsScreen extends ConsumerStatefulWidget {
  const WalletCardsScreen({super.key, this.initialWalletId});

  /// Langsung membuka aktivitas dompet ini (mis. dari kartu mini Keuangan).
  final String? initialWalletId;

  static Future<void> open(BuildContext context, {String? walletId}) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WalletCardsScreen(initialWalletId: walletId),
        ),
      );

  @override
  ConsumerState<WalletCardsScreen> createState() => _WalletCardsScreenState();
}

/// Posisi satu kartu di tumpukan.
class _Pose {
  const _Pose(this.y, this.scale, this.dim);

  final double y;
  final double scale;

  /// 0 = terang, 1 = diredupkan (kartu di belakang).
  final double dim;

  static _Pose lerp(_Pose a, _Pose b, double t) => _Pose(
    a.y + (b.y - a.y) * t,
    a.scale + (b.scale - a.scale) * t,
    a.dim + (b.dim - a.dim) * t,
  );
}

class _WalletCardsScreenState extends ConsumerState<WalletCardsScreen>
    with SingleTickerProviderStateMixin {
  /// Jarak antar kartu saat bertumpuk.
  static const _peek = 62.0;
  static const _gap = 14.0;
  static const _move = 560;
  static const _total = 700;
  static const _curve = Cubic(0.32, 0.72, 0, 1);

  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _total),
    value: 1,
  );
  final _scroll = ScrollController();

  String? _selected;
  Map<String, _Pose> _from = const {};
  double _sheetFrom = 0;

  // Tata letak terakhir, untuk mengambil posisi saat animasi diputus.
  List<Wallet> _ws = const [];
  double _cardH = 0;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialWalletId;
    _sheetFrom = _selected == null ? 0 : 1;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  _Pose _target(String id) {
    final i = _ws.indexWhere((w) => w.id == id);
    if (_selected == null) return _Pose(i * _peek, 1, 0);
    if (id == _selected) return const _Pose(0, 1, 0);
    final j = _ws
        .where((w) => w.id != _selected)
        .toList()
        .indexWhere((w) => w.id == id);
    return _Pose(_cardH + _gap + j * 12, math.max(0.82, 0.94 - j * 0.02), 1);
  }

  /// Jeda mulai tiap kartu (ms): kartu bergerak bergiliran.
  int _delay(String id) {
    final n = _ws.length;
    final i = _ws.indexWhere((w) => w.id == id);
    if (_selected == null) return (n - 1 - i) * 22;
    if (id == _selected) return 0;
    final j = _ws
        .where((w) => w.id != _selected)
        .toList()
        .indexWhere((w) => w.id == id);
    return math.min(_total - _move, 50 + j * 35);
  }

  double _progress(int delayMs, {int length = _move}) {
    final t = _ctrl.value * _total;
    final x = ((t - delayMs) / length).clamp(0.0, 1.0);
    return _curve.transform(x);
  }

  _Pose _pose(String id) {
    final to = _target(id);
    final from = _from[id];
    if (from == null) return to;
    return _Pose.lerp(from, to, _progress(_delay(id)));
  }

  double get _sheetTo => _selected == null ? 0 : 1;

  double _sheet() {
    final t = _progress(_selected == null ? 0 : 90);
    return _sheetFrom + (_sheetTo - _sheetFrom) * t;
  }

  void _select(String? id) {
    if (id == _selected) id = null;
    // Mulai dari posisi yang sedang tampil supaya animasi tidak melompat.
    _from = {for (final w in _ws) w.id: _pose(w.id)};
    _sheetFrom = _sheet();
    setState(() => _selected = id);
    if (id != null && _scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: _move),
        curve: _curve,
      );
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.value = 1;
    } else {
      _ctrl.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final snap = ref.watch(moneySnapshotProvider).value;
    final hide = ref.watch(hideAmountsProvider).value ?? false;

    if (snap == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    _ws = snap.wallets;
    if (_selected != null && !_ws.any((w) => w.id == _selected)) {
      _selected = null;
    }
    final selected = _ws.where((w) => w.id == _selected).firstOrNull;

    return PopScope(
      canPop: _selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(null);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l.wallets,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              tooltip: l.addWallet,
              onPressed: () => WalletFormSheet.open(context),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                0,
                AppSpace.xl,
                AppSpace.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.walletsTotal(_ws.length),
                    style: t.bodySmall?.copyWith(color: context.colors.muted),
                  ),
                  FitText(
                    signedRupiah(snap.totalBalance, hide: hide),
                    style: t.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) =>
                    _buildArea(context, box, snap, selected),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArea(
    BuildContext context,
    BoxConstraints box,
    MoneySnapshot snap,
    Wallet? selected,
  ) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final cardW = math.min(box.maxWidth - 2 * AppSpace.xl, 420.0);
    _cardH = cardW / walletCardAspect;
    final n = _ws.length;
    final listH = _cardH + math.max(0, n - 1) * _peek;
    final peeks = math.min(math.max(0, n - 1), 3) * 12.0;
    final stackH = math.max(listH, _cardH + _gap + peeks + 24);
    // Sheet aktivitas mulai di bawah kartu terpilih dan ujung kartu lain.
    final sheetTop = math.min(
      AppSpace.sm + _cardH + _gap + peeks + AppSpace.lg,
      math.max(0.0, box.maxHeight - 260),
    );
    final hPad = (box.maxWidth - cardW) / 2;
    // Isi kartu dibangun sekali per build, bukan tiap frame animasi. Selama
    // bergerak hanya posisinya yang berubah, gambarnya dipakai ulang.
    final cards = {
      for (final w in _ws) w.id: _cardBody(context, w, snap.balanceOf(w.id)),
    };

    final list = SingleChildScrollView(
      controller: _scroll,
      physics: _selected == null ? null : const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(hPad, AppSpace.sm, hPad, AppSpace.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!(ref.watch(walletCardTipHiddenProvider).value ?? true)) ...[
            const _LookTip(),
            const SizedBox(height: AppSpace.lg),
          ],
          SizedBox(
            height: stackH,
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                final order = [..._ws]
                  ..sort((a, b) {
                    // Kartu terpilih paling atas; sisanya urut daftar.
                    if (a.id == _selected) return 1;
                    if (b.id == _selected) return -1;
                    return _ws.indexOf(a).compareTo(_ws.indexOf(b));
                  });
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final w in order) _positioned(w, cards[w.id]!),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            l.cardTapHint,
            textAlign: TextAlign.center,
            style: t.bodySmall?.copyWith(color: context.colors.muted),
          ),
          const SizedBox(height: AppSpace.md),
          OutlinedButton(
            onPressed: () => WalletsScreen.open(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(l.walletManageOrder),
          ),
        ],
      ),
    );

    return Stack(
      children: [
        list,
        AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            final s = _sheet();
            final h = box.maxHeight - sheetTop;
            return Positioned(
              left: 0,
              right: 0,
              top: sheetTop,
              height: h,
              child: IgnorePointer(
                ignoring: s < 0.5,
                child: ExcludeSemantics(
                  excluding: s < 0.5,
                  child: Transform.translate(
                    offset: Offset(0, (1 - s) * (h + 40)),
                    child: s == 0 ? const SizedBox.shrink() : child,
                  ),
                ),
              ),
            );
          },
          child: selected == null
              ? const SizedBox.shrink()
              : RepaintBoundary(
                  child: _ActivitySheet(
                    wallet: selected,
                    snapshot: snap,
                    onClose: () => _select(null),
                  ),
                ),
        ),
      ],
    );
  }

  /// Kartu + bayangan, dibungkus [RepaintBoundary] supaya hasil gambarnya
  /// (foto, samaran, bayangan) tidak digambar ulang tiap frame.
  Widget _cardBody(BuildContext context, Wallet w, int balance) {
    final l = context.l10n;
    return Semantics(
      button: true,
      label: w.id == _selected
          ? l.walletCloseActivity(w.name)
          : l.walletOpenActivity(w.name),
      child: _PressScale(
        onTap: () => _select(w.id),
        child: RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x38000000),
                  blurRadius: 32,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: WalletCard(wallet: w, balance: balance),
          ),
        ),
      ),
    );
  }

  /// Posisi kartu di frame ini. Digeser dengan transform (tanpa layout ulang).
  Widget _positioned(Wallet w, Widget body) {
    final p = _pose(w.id);
    return Positioned(
      key: ValueKey(w.id),
      left: 0,
      right: 0,
      top: 0,
      height: _cardH,
      child: Transform.translate(
        offset: Offset(0, p.y),
        child: Transform.scale(
          scale: p.scale,
          alignment: Alignment.topCenter,
          child: Stack(
            fit: StackFit.expand,
            children: [
              body,
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3 * p.dim),
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mengecil sedikit saat ditekan.
class _PressScale extends StatefulWidget {
  const _PressScale({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => setState(() => _down = true),
    onTapCancel: () => setState(() => _down = false),
    onTapUp: (_) => setState(() => _down = false),
    onTap: widget.onTap,
    child: AnimatedScale(
      scale: _down ? 0.97 : 1,
      duration: const Duration(milliseconds: 200),
      curve: const Cubic(0.32, 0.72, 0, 1),
      child: widget.child,
    ),
  );
}

class _ActivitySheet extends StatelessWidget {
  const _ActivitySheet({
    required this.wallet,
    required this.snapshot,
    required this.onClose,
  });

  final Wallet wallet;
  final MoneySnapshot snapshot;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final c = context.colors;
    final txs = snapshot.transactions
        .where((x) => x.walletId == wallet.id || x.toWalletId == wallet.id)
        .take(30)
        .toList();

    Widget action(IconData icon, String label, VoidCallback onTap) => Expanded(
      child: Material(
        color: c.subtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.xs,
                vertical: AppSpace.md,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: c.primary,
                    foregroundColor: c.onPrimary,
                    child: Icon(icon, size: 18),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  FitText(
                    label,
                    alignment: Alignment.center,
                    style: t.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Material(
      color: c.surface,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              blurRadius: 30,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                AppSpace.xs,
                AppSpace.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.walletActivity(wallet.name),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l.walletCloseActivity(wallet.name),
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                AppSpace.sm,
                AppSpace.xl,
                AppSpace.md,
              ),
              child: Row(
                children: [
                  action(
                    Icons.add,
                    l.record,
                    () =>
                        TxFormScreen.open(context, initialWalletId: wallet.id),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  action(
                    Icons.swap_horiz,
                    l.transfer,
                    () => TxFormScreen.open(
                      context,
                      initialWalletId: wallet.id,
                      initialType: 'transfer',
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  action(
                    Icons.style_outlined,
                    l.walletActLook,
                    () => WalletCoverScreen.open(context, wallet),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
              child: Text(
                l.walletRecentTx,
                style: t.bodySmall?.copyWith(
                  color: c.muted,
                  fontWeight: FontWeight.w600,
                  fontSize: AppFontSize.caption,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            Expanded(
              child: txs.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpace.xl),
                      child: Text(
                        l.walletNoTx,
                        style: t.bodySmall?.copyWith(color: c.muted),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        AppSpace.xl,
                        0,
                        AppSpace.xl,
                        AppSpace.lg + MediaQuery.paddingOf(context).bottom,
                      ),
                      itemCount: txs.length,
                      itemBuilder: (context, i) => TxRow(
                        tx: txs[i],
                        snapshot: snapshot,
                        showDivider: i < txs.length - 1,
                        onTap: () =>
                            TxFormScreen.open(context, existing: txs[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Petunjuk sekali tampil: kartu bisa diberi desain atau foto kartu sendiri.
class _LookTip extends ConsumerWidget {
  const _LookTip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.xs,
        AppSpace.md,
      ),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(Icons.style_outlined, color: c.onPrimarySoft),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.cardTipTitle,
                  style: t.bodyMedium?.copyWith(
                    color: c.onPrimarySoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l.cardTipBody,
                  style: t.bodySmall?.copyWith(color: c.onPrimarySoft),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l.cardTipClose,
            onPressed: () => ref.read(walletCardRepositoryProvider).hideTip(),
            icon: Icon(Icons.close, size: 20, color: c.onPrimarySoft),
          ),
        ],
      ),
    );
  }
}
