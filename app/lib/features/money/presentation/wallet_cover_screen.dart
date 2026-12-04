import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/image_viewer.dart';
import '../../../providers.dart';
import '../data/wallet_card_repository.dart';
import '../domain/wallet_cover.dart';
import 'wallet_card_face.dart';

/// Atur tampilan kartu dompet: warna, gradien, motif, atau foto kartu
/// sendiri (hanya di HP ini), plus samaran nomor dan sembunyikan saldo.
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
  late CoverKind _tab;

  /// Foto yang dipilih di layar ini; yang tidak dipakai dihapus saat keluar.
  final _picked = <String>{};
  bool _done = false;

  // Diambil di awal: ref tidak boleh dipakai di dispose.
  late final WalletCardRepository _repo;

  @override
  void initState() {
    super.initState();
    final w = widget.wallet;
    _repo = ref.read(walletCardRepositoryProvider);
    _savedCover = WalletCover.parse(w.color, w.type);
    _savedLook =
        ref.read(walletCardLookProvider(w.id)).value ?? const WalletCardLook();
    _cover = _savedCover;
    _look = _savedLook;
    _tab = _look.imagePath != null ? CoverKind.pattern : _cover.kind;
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

  Future<void> _pickPhoto() async {
    final source = await showImageSourcePicker(context);
    if (source == null || !mounted) return;
    final path = await ref
        .read(attachmentRepositoryProvider)
        .pickAndStoreImage(source: source);
    if (path == null || !mounted) return;
    _picked.add(path);
    setState(() {
      _tab = CoverKind.pattern;
      _look = _look.copyWith(
        imagePath: path,
        zoom: 1,
        posY: 0.5,
        text: CardText.balance,
      );
    });
  }

  void _setTab(CoverKind kind) => setState(() {
    _tab = kind;
    if (kind == CoverKind.pattern) {
      if (_cover.kind != CoverKind.pattern) {
        _cover = WalletCover.pattern(WalletCover.patternPresets.keys.first);
      }
      return;
    }
    // Warna/gradien tidak memakai foto.
    _look = _look.copyWith(clearImage: true);
    if (_cover.kind != kind) {
      _cover = kind == CoverKind.color
          ? WalletCover.color(WalletCover.colorPresets.keys.first)
          : WalletCover.gradient(WalletCover.gradientPresets.keys.first);
    }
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
    final t = Theme.of(context).textTheme;
    final c = context.colors;
    final w = widget.wallet;
    final balance =
        ref.watch(moneySnapshotProvider).value?.balanceOf(w.id) ?? 0;
    final hasPhoto = _look.imagePath != null;

    final presets = switch (_tab) {
      CoverKind.color => [
        for (final k in WalletCover.colorPresets.keys) WalletCover.color(k),
      ],
      CoverKind.gradient => [
        for (final k in WalletCover.gradientPresets.keys)
          WalletCover.gradient(k),
      ],
      CoverKind.pattern => [
        for (final k in WalletCover.patternPresets.keys) WalletCover.pattern(k),
      ],
    };

    Widget section(List<Widget> children) => AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Text(
        text,
        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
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

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.coverWalletLine(w.name),
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
            Text(
              l.coverTitle,
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.sm,
          AppSpace.xl,
          AppSpace.xxxl,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Semantics(
                label: l.coverPreview(w.name),
                child: AspectRatio(
                  aspectRatio: walletCardAspect,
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
          const SizedBox(height: AppSpace.lg),
          section([
            SegmentedButton<CoverKind>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: CoverKind.color,
                  label: FitText(l.coverColor),
                ),
                ButtonSegment(
                  value: CoverKind.gradient,
                  label: FitText(l.coverGradient),
                ),
                ButtonSegment(
                  value: CoverKind.pattern,
                  label: FitText(l.coverImage),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => _setTab(s.first),
            ),
            const SizedBox(height: AppSpace.md),
            if (_tab == CoverKind.pattern) ...[
              FilledButton.icon(
                onPressed: _pickPhoto,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(hasPhoto ? l.coverReplacePhoto : l.coverPickPhoto),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                l.coverOrSample,
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
              const SizedBox(height: AppSpace.sm),
            ],
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final p in presets)
                  _Swatch(
                    cover: p,
                    label: coverPresetLabel(l, p.key),
                    selected: p == _cover && !hasPhoto,
                    onTap: () => setState(() {
                      _cover = p;
                      _look = _look.copyWith(clearImage: true);
                    }),
                  ),
              ],
            ),
          ]),
          if (hasPhoto) ...[
            const SizedBox(height: AppSpace.md),
            section([
              heading(l.coverAdjust),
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
            ]),
          ],
          const SizedBox(height: AppSpace.md),
          section([
            heading(l.coverTextTitle),
            SegmentedButton<CardText>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: CardText.full,
                  label: FitText(l.coverTextFull),
                ),
                ButtonSegment(
                  value: CardText.balance,
                  label: FitText(l.coverTextBalance),
                ),
                ButtonSegment(
                  value: CardText.none,
                  label: FitText(l.coverTextNone),
                ),
              ],
              selected: {_look.text},
              onSelectionChanged: (s) =>
                  setState(() => _look = _look.copyWith(text: s.first)),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(l.coverTextHint, style: t.bodySmall?.copyWith(color: c.muted)),
          ]),
          const SizedBox(height: AppSpace.md),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
            child: Column(
              children: [
                SwitchListTile(
                  value: _look.blur,
                  onChanged: (v) =>
                      setState(() => _look = _look.copyWith(blur: v)),
                  title: Text(l.coverBlur),
                  subtitle: Text(l.coverBlurSub),
                ),
                if (_look.blur)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.lg,
                    ),
                    child: slider(
                      label: l.coverBlurPos,
                      valueText: '${(_look.blurY * 100).round()}%',
                      value: _look.blurY,
                      min: 0.05,
                      max: 0.85,
                      onChanged: (v) =>
                          setState(() => _look = _look.copyWith(blurY: v)),
                    ),
                  ),
                SwitchListTile(
                  value: _look.hideBalance,
                  onChanged: (v) =>
                      setState(() => _look = _look.copyWith(hideBalance: v)),
                  title: Text(l.coverHideBalance),
                  subtitle: Text(l.coverHideBalanceSub),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Container(
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              color: c.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, size: 20, color: c.onPrimarySoft),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(
                    l.coverPrivacy,
                    style: t.bodySmall?.copyWith(
                      color: c.onPrimarySoft,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.sm,
            AppSpace.xl,
            AppSpace.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(l.cancel),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(l.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.cover,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final WalletCover cover;
  final String label;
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
        child: Container(
          width: 72,
          padding: const EdgeInsets.all(AppSpace.xs),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? c.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 38,
                width: 60,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: CoverBackground(cover: cover),
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              FitText(
                label,
                alignment: Alignment.center,
                style: t.bodySmall?.copyWith(fontSize: AppFontSize.caption),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
