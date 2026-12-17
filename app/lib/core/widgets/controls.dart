import 'package:flutter/material.dart';

import '../format.dart';
import '../theme.dart';
import '../tokens.dart';
import 'common.dart';

/// Huruf mesin ketik untuk isi jurnal (desain 2027). Courier New di desktop;
/// HP Android memakai monospace bawaan sistem.
TextStyle journalStyle(
  BuildContext context, {
  double size = AppFontSize.bodyLg,
  FontWeight weight = FontWeight.w400,
  Color? color,
  double height = 1.55,
}) => TextStyle(
  fontFamily: 'Courier New',
  fontFamilyFallback: const ['monospace', 'Courier', 'Cousine'],
  fontSize: size,
  fontWeight: weight,
  height: height,
  color: color ?? context.colors.ink,
);

enum RoundTone { surface, soft, filled }

/// Tombol ikon bulat: kembali, tutup, cari, mic, scan.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 40,
    this.iconSize = 20,
    this.tone = RoundTone.surface,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final RoundTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      RoundTone.surface => (c.surface, c.ink),
      RoundTone.soft => (c.primarySoft, c.onPrimarySoft),
      RoundTone.filled => (c.primary, c.onPrimary),
    };
    final button = Material(
      color: bg,
      shape: CircleBorder(
        side: tone == RoundTone.surface
            ? BorderSide(color: c.line)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: iconSize, color: fg),
        ),
      ),
    );
    final wrapped = Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: tooltip != null,
      child: button,
    );
    return tooltip == null
        ? wrapped
        : Tooltip(message: tooltip!, child: wrapped);
  }
}

/// Segmen berbentuk kapsul di atas track: Dompet | Anggaran | Riwayat.
class PillSegments<T> extends StatelessWidget {
  const PillSegments({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.expand = true,
    this.colors,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Lebar penuh (segmen sama lebar) atau seukuran isi.
  final bool expand;

  /// Warna teks segmen terpilih per nilai (mis. Keluar merah, Masuk hijau).
  final List<Color?>? colors;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    Widget segment(int i) {
      final on = values[i] == selected;
      final style = t.bodyMedium?.copyWith(
        fontSize: AppFontSize.body,
        fontWeight: on ? FontWeight.w600 : FontWeight.w500,
        color: on ? (colors?[i] ?? c.ink) : c.muted,
      );
      final child = Semantics(
        button: true,
        selected: on,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: () => onChanged(values[i]),
          child: AnimatedContainer(
            duration: AppMotion.short,
            curve: AppMotion.curve,
            alignment: Alignment.center,
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.xs,
            ),
            decoration: segmentDecoration(c, selected: on),
            child: expand
                ? FitText(labels[i], alignment: Alignment.center, style: style)
                : Text(labels[i], maxLines: 1, softWrap: false, style: style),
          ),
        ),
      );
      return expand ? Expanded(child: child) : child;
    }

    return Container(
      padding: const EdgeInsets.all(AppSpace.xs),
      decoration: BoxDecoration(
        color: c.track,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [for (var i = 0; i < values.length; i++) segment(i)],
      ),
    );
  }
}

/// Judul bagian + tautan kecil di kanan ("Hari ini" · "Lihat semua").
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.titleSmall?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (action != null && onAction == null)
            Text(
              action!,
              style: t.bodySmall?.copyWith(
                color: c.muted,
                fontSize: AppFontSize.meta,
              ),
            )
          else if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: c.onPrimarySoft,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                textStyle: buttonTextStyle(
                  context,
                  const TextStyle(
                    fontSize: AppFontSize.meta,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              child: Text(action!),
            ),
        ],
      ),
    );
  }
}

/// Label kecil berbentuk kapsul: "Besok", "Lv 4 · 320 XP", "#kopi".
class Pill extends StatelessWidget {
  const Pill(
    this.label, {
    super.key,
    this.background,
    this.foreground,
    this.icon,
    this.onTap,
    this.dense = false,
  });

  final String label;
  final Color? background;
  final Color? foreground;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = foreground ?? c.ink;
    final body = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? AppSpace.sm : AppSpace.md,
        vertical: dense ? AppSpace.xxs : 6,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 13 : 15, color: fg),
            const SizedBox(width: AppSpace.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: dense ? AppFontSize.caption : AppFontSize.meta,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
    return Material(
      color: background ?? c.surface,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
  }
}

/// Ikon di dalam lingkaran lembut: baris pengaturan, kategori, tagihan.
class SoftIcon extends StatelessWidget {
  const SoftIcon(
    this.icon, {
    super.key,
    this.color,
    this.background,
    this.size = 36,
  });

  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? c.primarySoft,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 0.5, color: color ?? c.onPrimarySoft),
    );
  }
}

/// Bilah progres tipis membulat (sisa aman, anggaran, target).
class ThinBar extends StatelessWidget {
  const ThinBar({
    super.key,
    required this.value,
    this.color,
    this.height = 8,
    this.background,
  });

  final double value;
  final Color? color;
  final double height;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: AnimatedProgressBar(
        value: value.isNaN ? 0 : value.clamp(0, 1).toDouble(),
        minHeight: height,
        backgroundColor: background ?? c.track,
        color: color ?? c.primary,
      ),
    );
  }
}

/// Kartu dengan baris-baris bergaris pemisah (pengaturan, rincian).
class RowsCard extends StatelessWidget {
  const RowsCard({super.key, required this.children, this.padding});

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      padding: padding ?? const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: AppSpace.lg,
                endIndent: AppSpace.lg,
                color: c.divider,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Label bagian huruf kapital kecil: "APLIKASI", "TRANSAKSI TERAKHIR".
class CapsLabel extends StatelessWidget {
  const CapsLabel(this.text, {super.key, this.padding, this.trailing});

  final String text;
  final EdgeInsetsGeometry? padding;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: AppFontSize.caption,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: context.colors.muted,
      ),
    );
    return Padding(
      padding:
          padding ??
          const EdgeInsets.fromLTRB(
            AppSpace.xs,
            AppSpace.lg,
            AppSpace.xs,
            AppSpace.sm,
          ),
      child: trailing == null
          ? Align(alignment: AlignmentDirectional.centerStart, child: label)
          : Row(
              children: [
                Expanded(child: label),
                trailing!,
              ],
            ),
    );
  }
}

/// Garis putus-putus berbentuk kotak membulat ("Buku baru", "Foto struk").
class DashedRRectPainter extends CustomPainter {
  DashedRRectPainter({
    required this.color,
    this.radius = AppRadius.lg,
    this.dash = 6,
    this.gap = 5,
  });

  final Color color;
  final double radius;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedRRectPainter old) =>
      old.color != color || old.radius != radius;
}

/// AppBar halaman dalam: tombol kembali bulat dan judul besar. Tetap memakai
/// [BackButton] supaya tooltip, semantik, dan `Navigator.maybePop` sama.
class BackAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BackAppBar({super.key, required this.title, this.actions = const []});

  final String title;
  final List<Widget> actions;

  static const _height = 68.0;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppBar(
      toolbarHeight: _height,
      automaticallyImplyLeading: false,
      titleSpacing: AppSpace.lg,
      title: Row(
        children: [
          // Lingkaran putih dari actionIconTheme (RoundGlyph).
          const BackButton(),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: FitText(
              title,
              style: TextStyle(
                fontSize: AppFontSize.display,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: c.ink,
              ),
            ),
          ),
        ],
      ),
      actions: [
        ...actions,
        const SizedBox(width: AppSpace.lg),
      ],
    );
  }
}

/// Pilihan berbentuk pil setinggi 44: terpilih = latar lembut aksen.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.primarySoft : c.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? c.primarySoft : c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: AppFontSize.body,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? c.onPrimarySoft : c.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nominal besar di tengah sheet (form tagihan, target): "Rp" + angka
/// dengan titik ribuan.
class BigAmountField extends StatelessWidget {
  const BigAmountField({
    super.key,
    required this.controller,
    required this.label,
    this.autofocus = false,
    this.errorText,
    this.onChanged,
  });

  final TextEditingController controller;

  /// Label untuk pembaca layar (tidak tampil).
  final String label;
  final bool autofocus;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: c.ink,
    );
    // "Rp" menempel di kiri angka; keduanya di tengah.
    return Semantics(
      label: label,
      textField: true,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('Rp', style: style),
              Flexible(
                child: IntrinsicWidth(
                  child: TextField(
                    controller: controller,
                    autofocus: autofocus,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsInputFormatter()],
                    onChanged: onChanged,
                    style: style,
                    decoration: InputDecoration(
                      hintText: '0',
                      hintStyle: style.copyWith(color: c.faint),
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: AppSpace.sm,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (errorText != null)
            Text(
              errorText!,
              style: TextStyle(fontSize: AppFontSize.meta, color: c.expense),
            ),
        ],
      ),
    );
  }
}

/// Pil "Desember ▾" untuk memilih bulan (bungkus dengan PopupMenuButton).
class DropPill extends StatelessWidget {
  const DropPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.only(left: AppSpace.lg, right: AppSpace.sm),
      decoration: ShapeDecoration(
        color: c.surface,
        shape: StadiumBorder(side: BorderSide(color: c.line)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppFontSize.body,
              fontWeight: FontWeight.w500,
              color: c.ink,
            ),
          ),
          Icon(Icons.arrow_drop_down_rounded, size: 22, color: c.ink),
        ],
      ),
    );
  }
}
