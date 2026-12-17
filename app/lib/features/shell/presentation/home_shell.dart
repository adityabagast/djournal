import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../../core/platform/platform_info.dart';
import '../../money/data/receipt_scan_service.dart';
import '../../money/providers/money_providers.dart';
import '../../lock/providers/lock_controller.dart';
import '../../../core/theme.dart';
import '../../home_widget/data/home_widget_sync.dart';
import '../../account/providers/account_controller.dart';
import '../../update/providers/update_controller.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/mascot.dart';
import '../../journal/presentation/entry_form_screen.dart';
import '../../journal/presentation/journal_screen.dart';
import '../../money/presentation/money_screen.dart';
import '../../money/presentation/quick_capture_sheet.dart';
import '../../money/presentation/tx_form_screen.dart';
import '../../report/presentation/report_screen.dart';
import '../../search/presentation/search_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../today/presentation/today_screen.dart';
import '../../../core/tokens.dart';
import '../providers/shell_providers.dart';
import 'home_dock.dart';

/// Kerangka utama: 4 tab yang bisa digeser + floating dock dengan tombol
/// tambah di tengah.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;
  final _pages = PageController();
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<Uri?>? _widgetClicks;

  /// Hanya diisi di Android.
  ReceiptScanService? _receipts;

  @override
  void initState() {
    super.initState();
    // Membaca provider sekali = menyalakan login + sync otomatis.
    ref.read(accountProvider);
    // Sync setiap app kembali dibuka dari background.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.read(accountProvider.notifier).sync();
        _openSharedReceipt();
      },
    );
    if (PlatformInfo.isAndroid) {
      // Cek versi baru di GitHub (paling sering sekali sehari, diam kalau offline).
      ref.read(updateProvider.notifier).autoCheck();
      ref.read(homeWidgetSyncProvider);
      HomeWidget.initiallyLaunchedFromHomeWidget().then(_openFromWidget);
      _widgetClicks = HomeWidget.widgetClicked.listen(_openFromWidget);
      // Gambar dari Bagikan › Nyawtat baru dibaca setelah app tidak terkunci.
      _receipts = ref.read(receiptScanServiceProvider);
      _receipts?.listenShared(_openSharedReceipt);
      ref.listenManual(
        lockProvider,
        (_, _) => _openSharedReceipt(),
        fireImmediately: true,
      );
    }
  }

  Future<void> _openSharedReceipt() async {
    final receipts = _receipts;
    if (receipts == null) return;
    final lock = ref.read(lockProvider);
    if (lock.loading || lock.locked) return;
    // Belum di depan: kunci PIN mungkin baru aktif saat app kembali tampil.
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;
    final path = await receipts.takeShared();
    if (path == null || !mounted) return;
    unawaited(TxFormScreen.open(context, sharedReceipt: path));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _widgetClicks?.cancel();
    _receipts?.listenShared(null);
    _pages.dispose();
    super.dispose();
  }

  /// Tombol di widget layar utama membuka app dengan URI
  /// nyawtat://tx atau nyawtat://write.
  void _openFromWidget(Uri? uri) {
    if (uri == null || !mounted) return;
    final nav = Navigator.of(context)..popUntil((r) => r.isFirst);
    switch (uri.host) {
      case 'tx':
        _goTo(_moneyTab);
        TxFormScreen.open(nav.context);
      case 'write':
        _goTo(_journalTab);
        EntryFormScreen.open(nav.context);
    }
  }

  /// Tap di dock langsung lompat (tanpa animasi melewati tab lain);
  /// animasi geser hanya saat jari menggeser halaman.
  void _goTo(int i) {
    setState(() => _index = i);
    ref.read(shellTabProvider.notifier).go(i);
    if (_pages.hasClients) {
      _pages.jumpToPage(i);
    } else {
      // Dibuka dari widget layar utama sebelum PageView sempat dibangun.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pages.hasClients) _pages.jumpToPage(i);
      });
    }
  }

  static const _moneyTab = AppTab.money;
  static const _journalTab = AppTab.journal;

  static const _tabs = [
    TodayScreen(),
    MoneyScreen(),
    JournalScreen(),
    ReportScreen(),
  ];

  /// Tombol + di dock: catat cepat (R.2); di tab Jurnal langsung menulis
  /// catatan baru.
  Future<void> _openQuickAdd() async {
    if (_index == _journalTab) {
      await EntryFormScreen.open(context);
      return;
    }
    await QuickCaptureSheet.open(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final account = ref.watch(accountProvider);
    // Pindah tab dari dalam layar (mis. "Lihat semua" di Beranda).
    ref.listen(shellTabProvider, (_, tab) {
      if (tab != _index) _goTo(tab);
    });

    final navItems = [
      (Icons.home_outlined, l.navHome, 'Ctrl+1'),
      (Icons.account_balance_wallet_outlined, l.navMoneyShort, 'Ctrl+2'),
      (Icons.menu_book_outlined, l.navJournal, 'Ctrl+3'),
      (Icons.insights_rounded, l.navInsight, 'Ctrl+4'),
    ];

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyN, control: true):
            _openQuickAdd,
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true):
            _openQuickAdd,
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
            _goTo(0),
        const SingleActivator(LogicalKeyboardKey.digit1, meta: true): () =>
            _goTo(0),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
            _goTo(1),
        const SingleActivator(LogicalKeyboardKey.digit2, meta: true): () =>
            _goTo(1),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
            _goTo(2),
        const SingleActivator(LogicalKeyboardKey.digit3, meta: true): () =>
            _goTo(2),
        const SingleActivator(LogicalKeyboardKey.digit4, control: true): () =>
            _goTo(3),
        const SingleActivator(LogicalKeyboardKey.digit4, meta: true): () =>
            _goTo(3),
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            SearchScreen.open(context),
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () =>
            SearchScreen.open(context),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = PlatformInfo.isWideScreen(constraints.maxWidth);

            if (isWide) {
              return Scaffold(
                body: Row(
                  children: [
                    _DesktopSidebar(
                      selectedIndex: _index,
                      onSelect: _goTo,
                      onAdd: _openQuickAdd,
                      account: account,
                      items: navItems,
                    ),
                    Expanded(
                      child: IndexedStack(index: _index, children: _tabs),
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              body: Stack(
                children: [
                  SafeArea(
                    bottom: false,
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (i) {
                        setState(() => _index = i);
                        ref.read(shellTabProvider.notifier).go(i);
                      },
                      children: [
                        for (final tab in _tabs) _KeepAlive(child: tab),
                      ],
                    ),
                  ),
                  // Disembunyikan saat mengetik supaya kolomnya tidak tertutup.
                  if (MediaQuery.viewInsetsOf(context).bottom == 0)
                    Positioned(
                      left: HomeDock.sideMargin(constraints.maxWidth),
                      right: HomeDock.sideMargin(constraints.maxWidth),
                      bottom:
                          HomeDock.bottomMargin +
                          MediaQuery.paddingOf(context).bottom,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: HomeDock(
                            index: _index,
                            onSelect: _goTo,
                            onAdd: _openQuickAdd,
                            items: [
                              for (final (icon, label, _) in navItems)
                                (icon, label),
                            ],
                            addLabel: l.add,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.selectedIndex,
    required this.onSelect,
    required this.onAdd,
    required this.account,
    required this.items,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final AccountState account;
  final List<(IconData, String, String)> items;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final sidebarBg = c.isDark
        ? const Color(0xFF141A17)
        : const Color(0xFFEAEFEB);

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: sidebarBg,
        border: Border(right: BorderSide(color: c.line)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.xl, AppSpace.lg, AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF9F0),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: c.line),
                ),
                child: const Center(child: Mascot(MascotPose.halo, size: 26)),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nyawtat',
                      style: TextStyle(
                        fontSize: AppFontSize.title,
                        fontWeight: FontWeight.w700,
                        color: c.ink,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    _SyncStatusBadge(account: account),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Material(
            color: c.primary,
            borderRadius: BorderRadius.circular(AppRadius.md),
            elevation: 2,
            shadowColor: c.primary.withValues(alpha: 0.3),
            child: InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.lg,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Icon(Icons.add, color: c.onPrimary, size: 18),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        l.quickAdd,
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: AppFontSize.body,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.sm,
                        vertical: AppSpace.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text(
                        'Ctrl+N',
                        style: TextStyle(
                          color: c.onPrimary,
                          fontSize: AppFontSize.caption,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          for (var i = 0; i < items.length; i++) ...[
            _DesktopNavItem(
              icon: items[i].$1,
              label: items[i].$2,
              shortcut: items[i].$3,
              selected: selectedIndex == i,
              onTap: () => onSelect(i),
            ),
            const SizedBox(height: AppSpace.xs),
          ],
          const Spacer(),
          Divider(color: c.line, height: 1),
          const SizedBox(height: AppSpace.sm),
          _DesktopNavItem(
            icon: Icons.settings_outlined,
            label: l.settings,
            shortcut: '',
            selected: false,
            onTap: () => SettingsScreen.open(context),
          ),
        ],
      ),
    );
  }
}

class _DesktopNavItem extends StatelessWidget {
  const _DesktopNavItem({
    required this.icon,
    required this.label,
    required this.shortcut,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String shortcut;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: selected ? c.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: selected ? c.line : Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: selected ? c.primary : c.muted),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: AppFontSize.body,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? c.primary : c.muted,
                  ),
                ),
              ),
              if (shortcut.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.xs,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? c.primarySoft
                        : (c.isDark
                              ? Colors.white10
                              : Colors.black.withValues(alpha: 0.05)),
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    shortcut,
                    style: TextStyle(
                      fontSize: AppFontSize.caption,
                      fontWeight: FontWeight.w500,
                      color: selected ? c.onPrimarySoft : c.faint,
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

class _SyncStatusBadge extends StatelessWidget {
  const _SyncStatusBadge({required this.account});

  final AccountState account;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (account.syncing) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 8,
            height: 8,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              color: c.primary,
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          Text(
            'Menyinkronkan...',
            style: TextStyle(
              fontSize: AppFontSize.caption,
              color: c.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }
    if (account.loggedIn) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: c.income, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpace.xs),
          Flexible(
            child: Text(
              'Tersinkron',
              style: TextStyle(
                fontSize: AppFontSize.caption,
                color: c.income,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: c.faint, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpace.xs),
        Flexible(
          child: Text(
            'Offline (Lokal)',
            style: TextStyle(
              fontSize: AppFontSize.caption,
              color: c.muted,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Menjaga tab tetap hidup setelah digeser keluar layar, supaya posisi
/// scroll dan filternya tidak hilang (seperti IndexedStack dulu).
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
