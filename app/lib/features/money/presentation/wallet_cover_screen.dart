import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../data/card_photo_service.dart';
import '../data/wallet_card_repository.dart';
import '../domain/wallet_cover.dart';
import 'wallet_card_face.dart';

enum _Tab { template, design, photo }

/// Atur tampilan kartu dompet: template merek bank/e-wallet, desain orisinal
/// (dengan saran dari nama dompet), warna/gradien, atau foto kartu sendiri yang
/// dipindai, dipotong, dan diluruskan di HP, dengan nomor kartu disamarkan.
class WalletCoverScreen extends ConsumerStatefulWidget {
  const WalletCoverScreen({super.key, required this.wallet});

  final Wallet wallet;

  static Future<void> open(BuildContext context, Wallet wallet) => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => WalletCoverScreen(wallet: wallet)));

  @override
  ConsumerState<WalletCoverScreen> createState() => _WalletCoverScreenState();
}

class _WalletCoverScreenState extends ConsumerState<WalletCoverScreen> {
  late final WalletCover _savedCover;
  late final WalletCardLook _savedLook;
  late WalletCover _cover;
  late WalletCardLook _look;
  late _Tab _tab;

  /// Kelompok yang tampil di tab Template.
  late CardDesignGroup _group;
  bool _busy = false;

  /// Foto yang dipilih di layar ini; yang tidak dipakai dihapus saat keluar.
  final _picked = <String>{};
  bool _done = false;

  // Diambil di awal: ref tidak boleh dipakai di dispose.
  late final WalletCardRepository _repo;
  late final CardPhotoService _photos;

  @override
  void initState() {
    super.initState();
    final w = widget.wallet;
    _repo = ref.read(walletCardRepositoryProvider);
    _photos = ref.read(cardPhotoServiceProvider);
    _savedCover = WalletCover.parse(w.color, w.type);
    _savedLook =
        ref.read(walletCardLookProvider(w.id)).value ?? const WalletCardLook();
    _cover = _savedCover;
    _look = _savedLook;
    // Dompet yang tampilannya belum diatur langsung ke Template.
    _tab = _look.imagePath != null
        ? _Tab.photo
        : switch (_cover.kind) {
            CoverKind.template => _Tab.template,
            CoverKind.pattern => _Tab.design,
            _ => (w.color ?? '').isEmpty ? _Tab.template : _Tab.design,
          };
    final key = _cover.kind == CoverKind.template
        ? _cover.key
        : WalletCover.templateFor(w.name, w.type);
    _group =
        WalletCover.templates[key]?.group ??
        (w.type == 'ewallet' ? CardDesignGroup.ewallet : CardDesignGroup.bank);
  }

  @override
  void dispose() {
    if (!_done) _discardPicked(keep: null);
    super.dispose();
  }

  void _discardPicked({required String? keep}) {
    for (final path in _picked) {
      if (path != keep) _repo.deleteImage(path);
    }
    _picked.clear();
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _scan() async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await _photos.scan();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case CardScanned(:final path):
        await _usePhoto(path, scanned: true);
      case CardScanCancelled():
        break;
      case CardScanUnavailable():
        _toast(context.l10n.coverScanUnavailable);
    }
  }

  Future<void> _pickGallery() async {
    if (_busy) return;
    final path = await ref
        .read(attachmentRepositoryProvider)
        .pickAndStoreImage(source: ImageSource.gallery);
    if (path == null || !mounted) return;
    await _usePhoto(path, scanned: false);
  }

  Future<void> _usePhoto(String path, {required bool scanned}) async {
    final l = context.l10n;
    _picked.add(path);
    setState(() {
      _tab = _Tab.photo;
      _busy = _photos.canScan;
      _look = _look.copyWith(
        imagePath: path,
        zoom: 1,
        posY: 0.5,
        text: CardText.balance,
        blur: true,
      );
    });
    if (!_photos.canScan) return;
    final band = await _photos.findNumberBand(path);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (band != null && _look.imagePath == path) {
        _look = _look.copyWith(blurY: band);
      }
    });
    if (_look.imagePath != path) return;
    _toast(
      band == null
          ? l.coverNumberNotFound
          : scanned
          ? l.coverScanDone
          : l.coverNumberBlurred,
    );
  }

  void _pickCover(WalletCover cover) => setState(() {
    _cover = cover;
    _look = _look.copyWith(clearImage: true);
  });

  Future<void> _save() async {
    final w = widget.wallet;
    if (_cover != _savedCover) {
      await ref
          .read(moneyRepositoryProvider)
          .updateWalletColor(w.id, _cover.encode());
    }
    await _repo.saveLook(w.id, _look, previous: _savedLook);
    _discardPicked(keep: _look.imagePath);
    _done = true;
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final w = widget.wallet;
    final balance =
        ref.watch(moneySnapshotProvider).value?.balanceOf(w.id) ?? 0;

    return Scaffold(
      appBar: BackAppBar(title: l.coverTitle),
      body: LayoutBuilder(
        builder: (context, box) {
          // Pratinjau tetap di atas; galeri di bawahnya yang digulir.
          final previewW = math.min(
            math.min(400.0, box.maxWidth - 2 * AppSpace.xl),
            box.maxHeight * 0.3 * walletCardAspect,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.xl,
                  AppSpace.xs,
                  AppSpace.xl,
                  AppSpace.md,
                ),
                child: Center(
                  child: SizedBox(
                    width: previewW,
                    child: Semantics(
                      label: l.coverPreview(w.name),
                      child: AspectRatio(
                        aspectRatio: walletCardAspect,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: walletShadow,
                          ),
                          child: WalletCard(
                            wallet: w,
                            balance: balance,
                            cover: _cover,
                            look: _look,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
                child: PillSegments<_Tab>(
                  values: _Tab.values,
                  labels: [
                    l.coverTabTemplate,
                    l.coverTabDesign,
                    l.coverTabPhoto,
                  ],
                  selected: _tab,
                  onChanged: (v) => setState(() => _tab = v),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.xl,
                    AppSpace.md,
                    AppSpace.xl,
                    AppSpace.xxxl,
                  ),
                  children: [
                    ...switch (_tab) {
                      _Tab.template => _templateTab(l),
                      _Tab.design => [..._designTab(l), ..._colorTab(l)],
                      _Tab.photo => _photoTab(l),
                    },
                    const SizedBox(height: AppSpace.lg),
                    _textSection(l),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.sm,
            AppSpace.xl,
            AppSpace.md,
          ),
          child: FilledButton(
            onPressed: _busy ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(l.save),
          ),
        ),
      ),
    );
  }

  Widget _heading(String text) =>
      CapsLabel(text, padding: const EdgeInsets.only(bottom: AppSpace.sm));

  /// Grid [columns] kolom yang tingginya mengikuti isi.
  Widget _grid(int columns, List<Widget> children) => LayoutBuilder(
    builder: (context, box) {
      const gap = AppSpace.sm;
      final tileW = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: AppSpace.md,
        children: [
          for (final child in children) SizedBox(width: tileW, child: child),
        ],
      );
    },
  );

  List<Widget> _templateTab(AppLocalizations l) {
    final w = widget.wallet;
    final hasPhoto = _look.imagePath != null;
    final suggested = WalletCover.templateFor(w.name, w.type);
    Widget tiles(Iterable<String> keys) => _grid(3, [
      for (final k in keys)
        _CoverTile(
          cover: WalletCover.template(k),
          label: WalletCover.templates[k]!.label,
          aspect: walletCardAspect,
          selected: !hasPhoto && _cover == WalletCover.template(k),
          onTap: () => _pickCover(WalletCover.template(k)),
        ),
    ]);
    return [
      if (suggested != null) ...[
        _heading(l.coverSuggested(w.name)),
        tiles([suggested]),
        const SizedBox(height: AppSpace.lg),
      ],
      Wrap(
        spacing: AppSpace.sm,
        children: [
          for (final (group, label) in [
            (CardDesignGroup.bank, l.coverGroupBank),
            (CardDesignGroup.ewallet, l.coverGroupEwallet),
          ])
            ChoicePill(
              label: label,
              selected: _group == group,
              onTap: () => setState(() => _group = group),
            ),
        ],
      ),
      const SizedBox(height: AppSpace.md),
      tiles([
        for (final e in WalletCover.templates.entries)
          if (e.value.group == _group) e.key,
      ]),
      const SizedBox(height: AppSpace.lg),
      Text(
        l.coverTemplateNote,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: context.colors.muted),
      ),
    ];
  }

  List<Widget> _designTab(AppLocalizations l) {
    final hasPhoto = _look.imagePath != null;
    Widget group(String title, List<String> keys) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(title),
          _grid(4, [
            for (final k in keys)
              _CoverTile(
                cover: WalletCover.pattern(k),
                label: coverPresetLabel(l, k),
                showLabel: false,
                aspect: 1.6,
                selected:
                    !hasPhoto &&
                    _cover.kind == CoverKind.pattern &&
                    _cover.key == k,
                onTap: () => _pickCover(WalletCover.pattern(k)),
              ),
          ]),
        ],
      ),
    );
    final w = widget.wallet;
    return [
      group(l.coverSuggested(w.name), WalletCover.suggestFor(w.name, w.type)),
      for (final e in WalletCover.designGroups.entries)
        group(switch (e.key) {
          CardDesignGroup.bank => l.coverGroupBank,
          CardDesignGroup.ewallet => l.coverGroupEwallet,
          CardDesignGroup.motif => l.coverGroupMotif,
        }, e.value),
      Text(
        l.coverDesignNote,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: context.colors.muted),
      ),
    ];
  }

  List<Widget> _colorTab(AppLocalizations l) {
    final hasPhoto = _look.imagePath != null;
    Widget group(String title, List<WalletCover> covers) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(title),
          _grid(4, [
            for (final cv in covers)
              _CoverTile(
                cover: cv,
                label: coverPresetLabel(l, cv.key),
                showLabel: false,
                aspect: 1.6,
                selected: !hasPhoto && cv == _cover,
                onTap: () => _pickCover(cv),
              ),
          ]),
        ],
      ),
    );
    return [
      group(l.coverSolid, [
        for (final k in WalletCover.colorPresets.keys) WalletCover.color(k),
      ]),
      group(l.coverGradient, [
        for (final k in WalletCover.gradientPresets.keys)
          WalletCover.gradient(k),
      ]),
    ];
  }

  List<Widget> _photoTab(AppLocalizations l) {
    final t = Theme.of(context).textTheme;
    final c = context.colors;
    final hasPhoto = _look.imagePath != null;
    Widget slider({
      required String label,
      required String valueText,
      required double value,
      required double min,
      required double max,
      required ValueChanged<double> onChanged,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: t.bodySmall)),
            Text(valueText, style: t.bodySmall?.copyWith(color: c.muted)),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          label: valueText,
          semanticFormatterCallback: (_) => valueText,
          onChanged: onChanged,
        ),
      ],
    );

    return [
      if (_photos.canScan) ...[
        FilledButton.icon(
          onPressed: _busy ? null : _scan,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: c.primarySoft,
            foregroundColor: c.onPrimarySoft,
          ),
          icon: const Icon(Icons.document_scanner_outlined, size: 20),
          label: Text(l.coverScan),
        ),
        const SizedBox(height: AppSpace.sm),
      ],
      OutlinedButton.icon(
        onPressed: _busy ? null : _pickGallery,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: c.surface,
          foregroundColor: c.ink,
        ),
        icon: const Icon(Icons.photo_library_outlined, size: 20),
        label: Text(l.coverGallery),
      ),
      if (_busy) ...[
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(child: Text(l.coverReading, style: t.bodySmall)),
          ],
        ),
      ],
      if (hasPhoto) ...[
        const SizedBox(height: AppSpace.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _look.blur,
                onChanged: (v) =>
                    setState(() => _look = _look.copyWith(blur: v)),
                title: Text(l.coverBlur),
                subtitle: Text(l.coverBlurSub),
              ),
              if (_look.blur)
                slider(
                  label: l.coverBlurPos,
                  valueText: '${(_look.blurY * 100).round()}%',
                  value: _look.blurY,
                  min: 0.05,
                  max: 0.85,
                  onChanged: (v) =>
                      setState(() => _look = _look.copyWith(blurY: v)),
                ),
              slider(
                label: l.coverZoom,
                valueText: '${(_look.zoom * 100).round()}%',
                value: _look.zoom,
                min: WalletCardLook.minZoom,
                max: WalletCardLook.maxZoom,
                onChanged: (v) =>
                    setState(() => _look = _look.copyWith(zoom: v)),
              ),
              slider(
                label: l.coverPosition,
                valueText: '${(_look.posY * 100).round()}%',
                value: _look.posY,
                min: 0,
                max: 1,
                onChanged: (v) =>
                    setState(() => _look = _look.copyWith(posY: v)),
              ),
              OutlinedButton(
                onPressed: () =>
                    setState(() => _look = _look.copyWith(clearImage: true)),
                child: Text(l.coverRemovePhoto),
              ),
            ],
          ),
        ),
      ],
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xs,
          AppSpace.md,
          AppSpace.xs,
          0,
        ),
        child: Text(
          l.coverPrivacy,
          style: t.bodySmall?.copyWith(color: c.muted, height: 1.5),
        ),
      ),
    ];
  }

  Widget _textSection(AppLocalizations l) {
    final t = Theme.of(context).textTheme;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(l.coverTextTitle),
        PillSegments<CardText>(
          values: const [CardText.full, CardText.balance, CardText.none],
          labels: [l.coverTextFull, l.coverTextBalance, l.coverTextNone],
          selected: _look.text,
          onChanged: (v) => setState(() => _look = _look.copyWith(text: v)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xs,
            AppSpace.sm,
            AppSpace.xs,
            AppSpace.md,
          ),
          child: Text(
            l.coverTextHint,
            style: t.bodySmall?.copyWith(color: c.muted),
          ),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.xs,
            vertical: AppSpace.xs,
          ),
          child: SwitchListTile(
            value: _look.hideBalance,
            onChanged: (v) =>
                setState(() => _look = _look.copyWith(hideBalance: v)),
            title: Text(
              l.coverHideBalance,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              l.coverHideBalanceSub,
              style: TextStyle(fontSize: AppFontSize.meta, color: c.muted),
            ),
          ),
        ),
      ],
    );
  }
}

/// Satu pilihan desain/warna: contoh kartu kecil dan namanya.
class _CoverTile extends StatelessWidget {
  const _CoverTile({
    required this.cover,
    required this.label,
    required this.aspect,
    required this.selected,
    required this.onTap,
    this.showLabel = true,
  });

  final WalletCover cover;
  final String label;
  final bool showLabel;
  final double aspect;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Column(
          children: [
            AnimatedContainer(
              duration: AppMotion.short,
              curve: AppMotion.curve,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: selected ? c.ink : Colors.transparent,
                  width: 2,
                ),
              ),
              child: AspectRatio(
                aspectRatio: aspect,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: CoverBackground(cover: cover),
                ),
              ),
            ),
            if (showLabel) ...[
              const SizedBox(height: AppSpace.xs),
              FitText(
                label,
                alignment: Alignment.center,
                style: t.bodySmall?.copyWith(
                  fontSize: AppFontSize.caption,
                  color: selected ? c.ink : c.muted,
                  fontWeight: selected ? FontWeight.w600 : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
