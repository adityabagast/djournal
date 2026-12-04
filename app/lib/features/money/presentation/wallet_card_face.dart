import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../domain/wallet_cover.dart';

/// Rasio kartu bank (ISO/IEC 7810 ID-1).
const walletCardAspect = 1.586;

String walletTypeLabel(AppLocalizations l, String type) => switch (type) {
  'cash' => l.walletTypeCash,
  'bank' => l.walletTypeBank,
  'ewallet' => l.walletTypeEwallet,
  _ => l.walletTypeOther,
};

String coverPresetLabel(AppLocalizations l, String key) => switch (key) {
  'hijau' => l.presetHijau,
  'biru' => l.presetBiru,
  'ungu' => l.presetUngu,
  'merah' => l.presetMerah,
  'cokelat' => l.presetCokelat,
  'arang' => l.presetArang,
  'teal' => l.presetTeal,
  'zaitun' => l.presetZaitun,
  'hutan' => l.presetHutan,
  'laut' => l.presetLaut,
  'bara' => l.presetBara,
  'anggur' => l.presetAnggur,
  'malam' => l.presetMalam,
  'mawar' => l.presetMawar,
  'kopi' => l.presetKopi,
  'lumut' => l.presetLumut,
  'kartu' => l.presetKartu,
  'ombak' => l.presetOmbak,
  'batik' => l.presetBatik,
  'senja' => l.presetSenja,
  _ => key,
};

/// Kartu dompet dengan tampilan tersimpan. [cover]/[look] diisi untuk
/// pratinjau di editor tampilan.
class WalletCard extends ConsumerWidget {
  const WalletCard({
    super.key,
    required this.wallet,
    required this.balance,
    this.compact = false,
    this.cover,
    this.look,
  });

  final Wallet wallet;
  final int balance;
  final bool compact;
  final WalletCover? cover;
  final WalletCardLook? look;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lk =
        look ??
        ref.watch(walletCardLookProvider(wallet.id)).value ??
        const WalletCardLook();
    final hide =
        (ref.watch(hideAmountsProvider).value ?? false) || lk.hideBalance;
    return WalletCardFace(
      name: wallet.name,
      typeLabel: walletTypeLabel(l, wallet.type),
      balanceLabel: l.cardBalanceLabel,
      balanceText: signedRupiah(balance, hide: hide),
      cover: cover ?? WalletCover.parse(wallet.color, wallet.type),
      look: lk,
      compact: compact,
    );
  }
}

/// Muka kartu dompet: latar ([WalletCover] atau foto), samaran nomor, nama,
/// jenis, dan saldo. Teks selalu putih di atas latar gelap.
class WalletCardFace extends StatelessWidget {
  const WalletCardFace({
    super.key,
    required this.name,
    required this.typeLabel,
    required this.balanceLabel,
    required this.balanceText,
    required this.cover,
    required this.look,
    this.compact = false,
  });

  final String name;
  final String typeLabel;
  final String balanceLabel;

  /// Sudah dimasking kalau saldo disembunyikan.
  final String balanceText;
  final WalletCover cover;
  final WalletCardLook look;

  /// Kartu mini (strip dompet di Keuangan).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final img = look.imagePath;
    final hasImg = img != null;
    final text = look.text;
    const white = Colors.white;
    const shadow = [
      Shadow(color: Color(0x40000000), blurRadius: 2, offset: Offset(0, 1)),
    ];
    final pad = compact
        ? const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
          )
        : const EdgeInsets.fromLTRB(AppSpace.xl, 18, AppSpace.xl, 18);

    // Latar: warna/gradien/motif, lalu foto kalau ada.
    final background = Stack(
      fit: StackFit.expand,
      children: [
        CoverBackground(cover: cover),
        if (hasImg)
          Transform.scale(
            scale: look.zoom,
            child: Image.file(
              File(img),
              fit: BoxFit.cover,
              alignment: Alignment(0, look.posY * 2 - 1),
              cacheWidth: 1200,
              // Foto hilang (mis. HP lain): tetap pakai latar dasar.
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        return ClipRRect(
          borderRadius: BorderRadius.circular(compact ? AppRadius.md : 18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              background,
              // Samaran nomor kartu: salinan latar yang diburamkan, dipotong
              // sebesar pita. Lebih ringan daripada BackdropFilter dan bisa
              // di-cache saat kartu bergerak.
              if (look.blur)
                ClipRect(
                  clipper: _BandClipper(
                    top: h * look.blurY,
                    height: compact ? 14 : 32,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: 10,
                          sigmaY: 10,
                          tileMode: TileMode.clamp,
                        ),
                        child: background,
                      ),
                      const ColoredBox(color: Color(0x2E282828)),
                    ],
                  ),
                ),
              if (hasImg && text != CardText.none)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x66000000),
                        Color(0x00000000),
                        Color(0x00000000),
                        Color(0x8C000000),
                      ],
                      stops: [0, 0.38, 0.52, 1],
                    ),
                  ),
                ),
              Padding(
                padding: pad,
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: white, shadows: shadow),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (text == CardText.full)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: compact ? AppFontSize.meta : 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (!compact) ...[
                              const SizedBox(width: AppSpace.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: AppSpace.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x47000000),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                ),
                                child: Text(
                                  typeLabel,
                                  style: const TextStyle(
                                    fontSize: AppFontSize.caption,
                                    fontWeight: FontWeight.w600,
                                    shadows: [],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      const Spacer(),
                      if (text != CardText.none) ...[
                        if (!compact)
                          Text(
                            balanceLabel,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xE6FFFFFF),
                            ),
                          ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            balanceText,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: compact ? AppFontSize.bodyLg : 24,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Memotong ke pita horizontal setinggi [height] mulai dari [top].
class _BandClipper extends CustomClipper<Rect> {
  const _BandClipper({required this.top, required this.height});

  final double top;
  final double height;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, top, size.width, height);

  @override
  bool shouldReclip(_BandClipper old) => old.top != top || old.height != height;
}

/// Latar kartu dari [WalletCover]: warna, gradien, atau motif.
class CoverBackground extends StatelessWidget {
  const CoverBackground({super.key, required this.cover});

  final WalletCover cover;

  @override
  Widget build(BuildContext context) {
    final cs = [for (final c in cover.colors) Color(c)];
    return switch (cover.kind) {
      CoverKind.color => ColoredBox(color: cs.first),
      CoverKind.gradient => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: cs,
          ),
        ),
      ),
      CoverKind.pattern => CustomPaint(painter: _PatternPainter(cover.key)),
    };
  }
}

class _PatternPainter extends CustomPainter {
  _PatternPainter(this.key);

  final String key;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Ukuran acuan 358 × 226 (kartu di layar 390 px).
    final k = size.width / 358;
    switch (key) {
      case 'kartu':
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment(-0.6, -1),
              end: Alignment(0.6, 1),
              colors: [Color(0xFF0B3D6B), Color(0xFF1A5F9E), Color(0xFF0B3D6B)],
              stops: [0, 0.55, 1],
            ).createShader(rect),
        );
        final ring = Paint()..color = const Color(0x17FFFFFF);
        canvas.drawCircle(
          Offset(size.width * 0.96, size.height * 1.28),
          160 * k,
          ring,
        );
        canvas.drawCircle(
          Offset(size.width * 1.04, size.height * 1.18),
          110 * k,
          Paint()..color = const Color(0x29FFFFFF),
        );
        final chip = RRect.fromRectAndRadius(
          Rect.fromLTWH(22 * k, 88 * k, 46 * k, 34 * k),
          Radius.circular(6 * k),
        );
        canvas.drawRRect(
          chip,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF0D48A), Color(0xFFB98E3A)],
            ).createShader(chip.outerRect),
        );
        final line = Paint()
          ..color = const Color(0x735A3C0A)
          ..strokeWidth = 2 * k;
        canvas.drawLine(Offset(22 * k, 105 * k), Offset(68 * k, 105 * k), line);
        canvas.drawLine(Offset(45 * k, 88 * k), Offset(45 * k, 122 * k), line);
      case 'ombak':
        canvas.drawRect(rect, Paint()..color = const Color(0xFF0E4D6E));
        final band = Paint()..color = const Color(0xFF16648A);
        final step = 16 * k;
        final maxR = math.sqrt(
          size.width * size.width + size.height * size.height,
        );
        final center = Offset(0, size.height);
        canvas.save();
        canvas.clipRect(rect);
        for (
          var r = maxR - maxR % (2 * step) + 2 * step;
          r > 0;
          r -= 2 * step
        ) {
          canvas.drawCircle(center, r, band);
          canvas.drawCircle(
            center,
            r - step,
            Paint()..color = const Color(0xFF0E4D6E),
          );
        }
        canvas.restore();
      case 'batik':
        canvas.drawRect(rect, Paint()..color = const Color(0xFF6E3418));
        final big = Paint()..color = const Color(0x59FFECC8);
        final small = Paint()..color = const Color(0x38FFECC8);
        final cell = 26 * k;
        for (var y = 0.0; y < size.height; y += cell) {
          for (var x = 0.0; x < size.width; x += cell) {
            canvas.drawCircle(
              Offset(x + cell * 0.25, y + cell * 0.25),
              5 * k,
              big,
            );
            canvas.drawCircle(
              Offset(x + cell * 0.75, y + cell * 0.75),
              3 * k,
              small,
            );
          }
        }
      default: // senja
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment(-0.17, -1),
              end: Alignment(0.17, 1),
              colors: [Color(0xFFE39A55), Color(0xFFC85E3C), Color(0xFF5A2F59)],
              stops: [0, 0.45, 1],
            ).createShader(rect),
        );
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => old.key != key;
}
