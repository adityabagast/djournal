import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import 'custom_accent_sheet.dart';
import '../../../core/tokens.dart';

/// Pengaturan › Tampilan: Sistem / Terang / Gelap (dengan gambar mini layar)
/// dan pilihan warna aksen.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final accentId = ref.watch(accentIdProvider).value ?? AccentPresets.sage.id;
    final recent = ref.watch(accentRecentProvider).value ?? const <String>[];
    final customSelected = AccentPresets.isHex(accentId);
    // Warna tombol Kustom: yang sedang dipakai, atau kustom terakhir.
    final customHex = customSelected
        ? AccentPresets.normalizeHex(accentId)
        : (recent.isEmpty ? null : recent.first);
    final hint = switch (mode) {
      ThemeMode.system => l.themeSystemHint,
      ThemeMode.light => l.themeLightHint,
      ThemeMode.dark => l.themeDarkHint,
    };

    void pick(ThemeMode m) =>
        ref.read(settingsRepositoryProvider).set('theme_mode', m.name);

    Future<void> pickCustom() async {
      final settings = ref.read(settingsRepositoryProvider);
      final hex = await CustomAccentSheet.open(
        context,
        initial: AccentPresets.resolve(customHex ?? accentId),
        recent: recent,
      );
      if (hex == null) return;
      await settings.set('accent_color', hex);
      await settings.set(
        'accent_recent',
        AccentPresets.addRecent(recent, hex).join(','),
      );
    }

    final c = context.colors;
    final hintStyle = TextStyle(fontSize: AppFontSize.body, color: c.muted);
    const hintPadding = EdgeInsets.fromLTRB(
      AppSpace.xs,
      AppSpace.sm,
      AppSpace.xs,
      0,
    );
    final accents = [
      for (final o in AccentPresets.all)
        _AccentOption(
          label: accentName(l, o.id),
          color: o.color,
          selected: accentId == o.id,
          onTap: () =>
              ref.read(settingsRepositoryProvider).set('accent_color', o.id),
        ),
      _AccentOption(
        label: l.accentCustom,
        semanticLabel: l.accentCustomA11y,
        color: customHex == null ? null : hexColor(customHex),
        icon: customHex == null
            ? Icons.add
            : (customSelected ? null : Icons.edit_outlined),
        selected: customSelected,
        onTap: pickCustom,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CapsLabel(
          l.themeTitle,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xs,
            0,
            AppSpace.xs,
            AppSpace.sm,
          ),
        ),
        Row(
          children: [
            for (final (m, label) in [
              (ThemeMode.system, l.themeSystem),
              (ThemeMode.light, l.themeLight),
              (ThemeMode.dark, l.themeDark),
            ]) ...[
              if (m != ThemeMode.system) const SizedBox(width: AppSpace.sm),
              Expanded(
                child: _ModeOption(
                  mode: m,
                  label: label,
                  selected: mode == m,
                  onTap: () => pick(m),
                ),
              ),
            ],
          ],
        ),
        Padding(
          padding: hintPadding,
          child: Text(hint, style: hintStyle),
        ),
        CapsLabel(l.accentTitle),
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.md,
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final cell = box.maxWidth / 4;
              return Wrap(
                runSpacing: AppSpace.sm,
                children: [
                  for (final a in accents)
                    SizedBox(
                      width: cell,
                      child: Center(child: a),
                    ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: hintPadding,
          child: Text(
            customSelected ? l.accentCustomHint(customHex!) : l.accentHint,
            style: hintStyle,
          ),
        ),
      ],
    );
  }
}

String accentName(AppLocalizations l, String id) => switch (id) {
  'sage' => l.accentSage,
  'ocean' => l.accentOcean,
  'violet' => l.accentViolet,
  'rose' => l.accentRose,
  'pink' => l.accentPink,
  'amber' => l.accentAmber,
  'teal' => l.accentTeal,
  _ => id,
};

/// Satu warna aksen: lingkaran warna dengan centang saat terpilih, plus
/// namanya. Mirip _ModeOption, tapi tanpa gambar mini. [color] null =
/// lingkaran pelangi (tombol Kustom yang belum punya warna); [icon]
/// tampil saat tidak terpilih.
class _AccentOption extends StatelessWidget {
  const _AccentOption({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final Color? color;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = this.color;
    final fg = color == null ? c.muted : readableOn(color);
    final mark = selected ? Icons.check : icon;
    return Tooltip(
      message: label,
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        button: true,
        label: semanticLabel ?? label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(AppSpace.xxs),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? c.ink : Colors.transparent,
                width: 2,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color ?? c.surface,
                border: color == null ? Border.all(color: c.line) : null,
              ),
              child: mark == null ? null : Icon(mark, size: 20, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: selected ? c.primary : c.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.sm,
              AppSpace.md,
              AppSpace.sm,
              AppSpace.md,
            ),
            child: Column(
              children: [
                _MiniScreen(mode: mode),
                const SizedBox(height: AppSpace.md),
                FitText(
                  label,
                  alignment: Alignment.center,
                  style: TextStyle(
                    fontSize: AppFontSize.body,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Gambar mini layar: terang, gelap, atau separuh-separuh untuk "Sistem".
class _MiniScreen extends StatelessWidget {
  const _MiniScreen({required this.mode});

  final ThemeMode mode;

  Widget _half(AppPalette p, {required bool left, required bool split}) {
    return Expanded(
      child: ColoredBox(
        color: p.background,
        child: Padding(
          padding: EdgeInsets.only(
            left: left ? AppSpace.sm : 0,
            top: AppSpace.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 5,
                child: left
                    ? Container(
                        width: 22,
                        decoration: BoxDecoration(
                          color: p.ink,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: AppSpace.xs),
              for (final h in [16.0, 24.0]) ...[
                Container(
                  height: h,
                  margin: EdgeInsets.only(
                    right: split && left ? 0 : AppSpace.sm,
                  ),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: split
                        ? (left
                              ? const BorderRadius.horizontal(
                                  left: Radius.circular(AppRadius.xs),
                                )
                              : const BorderRadius.horizontal(
                                  right: Radius.circular(AppRadius.xs),
                                ))
                        : BorderRadius.circular(AppRadius.xs),
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final split = mode == ThemeMode.system;
    final first = mode == ThemeMode.dark ? AppPalette.dark : AppPalette.light;
    return Container(
      width: 64,
      height: 104,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.line),
      ),
      child: Row(
        children: [
          _half(first, left: true, split: split),
          if (split) _half(AppPalette.dark, left: false, split: true),
        ],
      ),
    );
  }
}
