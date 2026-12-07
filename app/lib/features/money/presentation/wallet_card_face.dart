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
import '../domain/card_number_band.dart';
import '../domain/wallet_cover.dart';

/// Rasio kartu bank (ISO/IEC 7810 ID-1).
const walletCardAspect = cardAspect;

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
  'titan' => l.presetTitan,
  'emas' => l.presetEmas,
  'hitam' => l.presetHitam,
  'samudra' => l.presetSamudra,
  'zamrud' => l.presetZamrud,
  'segar' => l.presetSegar,
  'violet' => l.presetViolet,
  'langit' => l.presetLangit,
  'jingga' => l.presetJingga,
  'marun' => l.presetMarun,
  'holo' => l.presetHolo,
  'ombak' => l.presetOmbak,
  'batik' => l.presetBatik,
  'parang' => l.presetParang,
  'kawung' => l.presetKawung,
  'neon' => l.presetNeon,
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
  Widget build(BuildContext context) => LayoutBuilder(
    // Kartu yang sangat kecil (layar pendek/landscape) memakai ukuran teks
    // kartu mini supaya isinya tidak meluap.
    builder: (context, box) =>
        _face(box.maxHeight, small: compact || box.maxHeight < 150),
  );

  Widget _face(double h, {required bool small}) {
    final compact = small;
    final img = look.imagePath;
    final hasImg = img != null;
    final text = look.text;
    // Foto kartu: saldo di pita bawah yang diburamkan supaya tidak menimpa
    // tulisan di foto (nama pemilik, masa berlaku).
    final photoFoot = hasImg && !compact && text != CardText.none;
    const footH = 40.0;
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

    return Builder(
      builder: (context) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(compact ? AppRadius.md : 18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              background,
              // Samaran nomor kartu: salinan latar yang diburamkan, dipotong
              // sebesar pita. Lebih ringan daripada BackdropFilter dan bisa
              // di-cache saat kartu bergerak.
              if (look.blur && hasImg)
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
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: compact
                        ? const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x66000000),
                              Color(0x00000000),
                              Color(0x00000000),
                              Color(0x8C000000),
                            ],
                            stops: [0, 0.38, 0.52, 1],
                          )
                        : const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x6B000000), Color(0x00000000)],
                            stops: [0, 0.34],
                          ),
                  ),
                ),
              if (photoFoot)
                ClipRect(
                  clipper: _BandClipper(top: h - footH, height: footH),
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
                      const ColoredBox(color: Color(0x800A0E0C)),
                    ],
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
                            if (!compact && !hasImg) ...[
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
                      if (text != CardText.none && !photoFoot) ...[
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
              if (photoFoot)
                Positioned(
                  left: AppSpace.lg,
                  right: AppSpace.lg,
                  bottom: 0,
                  height: footH,
                  child: Row(
                    children: [
                      Text(
                        balanceLabel,
                        style: const TextStyle(
                          color: Color(0xE6FFFFFF),
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            balanceText,
                            maxLines: 1,
                            style: const TextStyle(
                              color: white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ),
                    ],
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

  static Shader _linear(
    Rect rect,
    double deg,
    List<Color> colors, [
    List<double>? stops,
  ]) {
    // Sudut gaya CSS: 0° ke atas, 90° ke kanan, 180° ke bawah.
    final r = deg * math.pi / 180;
    final d = Offset(math.sin(r), -math.cos(r));
    final half = (rect.width * d.dx.abs() + rect.height * d.dy.abs()) / 2;
    final c = rect.center;
    return ui.Gradient.linear(c - d * half, c + d * half, colors, stops);
  }

  static void _fill(Canvas canvas, Rect rect, Shader shader) =>
      canvas.drawRect(rect, Paint()..shader = shader);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;
    // Ukuran acuan 358 × 226 (kartu di layar 390 px).
    final k = w / 358;
    canvas.save();
    canvas.clipRect(rect);
    switch (key) {
      case 'kartu':
        _fill(
          canvas,
          rect,
          _linear(
            rect,
            135,
            const [Color(0xFF0B2A5B), Color(0xFF1D4E89), Color(0xFF0B2A5B)],
            const [0, 0.6, 1],
          ),
        );
        canvas.drawCircle(
          Offset(w * 0.96, h * 1.28),
          160 * k,
          Paint()..color = const Color(0x17FFFFFF),
        );
        canvas.drawCircle(
          Offset(w * 1.04, h * 1.18),
          110 * k,
          Paint()..color = const Color(0x29FFFFFF),
        );
      case 'titan':
        _fill(
          canvas,
          rect,
          _linear(
            rect,
            120,
            const [Color(0xFF2B2F33), Color(0xFF50565C), Color(0xFF23272A)],
            const [0, 0.45, 1],
          ),
        );
        final line = Paint()..color = const Color(0x0AFFFFFF);
        for (var x = 0.0; x < w; x += 3 * k) {
          canvas.drawRect(Rect.fromLTWH(x, 0, k, h), line);
        }
      case 'emas':
        _fill(
          canvas,
          rect,
          _linear(
            rect,
            135,
            const [Color(0xFF4A360B), Color(0xFF8A6A22), Color(0xFF4A360B)],
            const [0, 0.5, 1],
          ),
        );
        _fill(
          canvas,
          rect,
          _linear(
            rect,
            115,
            const [Color(0x00FFF0C8), Color(0x33FFF0C8), Color(0x00FFF0C8)],
            const [0.4, 0.48, 0.56],
          ),
        );
      case 'hitam':
        _fill(
          canvas,
          rect,
          _linear(rect, 160, const [Color(0xFF1A1B1D), Color(0xFF0B0B0C)]),
        );
        final ring = Paint()
          ..color = const Color(0x0DFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = k;
        for (var r = 14 * k; r < w * 1.2; r += 14 * k) {
          canvas.drawCircle(Offset(w, 0), r, ring);
        }
      case 'samudra':
        _fill(
          canvas,
          rect,
          _linear(rect, 180, const [Color(0xFF0A3D62), Color(0xFF0C4F80)]),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.15, h * 1.06),
            width: w * 1.1,
            height: h * 0.56,
          ),
          Paint()..color = const Color(0xFF17669A),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.85, h * 1.12),
            width: w * 1.1,
            height: h * 0.6,
          ),
          Paint()..color = const Color(0xFF1D78B0),
        );
      case 'zamrud':
        _fill(
          canvas,
          rect,
          _linear(rect, 160, const [Color(0xFF0F4D3A), Color(0xFF16775A)]),
        );
        final ring = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * k;
        canvas.drawCircle(
          Offset(w * 0.88, h * 0.32),
          77 * k,
          ring..color = const Color(0x2EFFFFFF),
        );
        canvas.drawCircle(
          Offset(w * 0.74, h * 0.44),
          64 * k,
          ring..color = const Color(0x1FFFFFFF),
        );
      case 'segar':
        _fill(
          canvas,
          rect,
          _linear(rect, 135, const [Color(0xFF0B6B3C), Color(0xFF0F8A4D)]),
        );
        canvas.drawCircle(
          Offset(w * 0.92, h * 0.08),
          93 * k,
          Paint()..color = const Color(0x26FFFFFF),
        );
        canvas.drawCircle(
          Offset(w * 0.06, h * 1.04),
          131 * k,
          Paint()..color = const Color(0x1AFFFFFF),
        );
      case 'violet':
        _fill(
          canvas,
          rect,
          _linear(rect, 135, const [Color(0xFF3B1F73), Color(0xFF5E37A6)]),
        );
        final dot = Paint()..color = const Color(0x21FFFFFF);
        final cell = 14 * k;
        for (var y = cell / 2; y < h; y += cell) {
          for (var x = cell / 2; x < w; x += cell) {
            canvas.drawCircle(Offset(x, y), 1.4 * k, dot);
          }
        }
      case 'langit':
        _fill(
          canvas,
          rect,
          _linear(rect, 135, const [Color(0xFF0B4F93), Color(0xFF1670BF)]),
        );
        final stripe = Paint()
          ..color = const Color(0x12FFFFFF)
          ..strokeWidth = 10 * k * math.sqrt2;
        for (var x = -h; x < w + h; x += 22 * k * math.sqrt2) {
          canvas.drawLine(Offset(x, 0), Offset(x + h, h), stripe);
        }
      case 'jingga':
        _fill(
          canvas,
          rect,
          _linear(rect, 135, const [Color(0xFF8E340B), Color(0xFFB9531A)]),
        );
        final ray = Paint()..color = const Color(0x12FFFFFF);
        final o = Offset(w, 0);
        final len = w * 1.5;
        for (var a = 90.0; a <= 180; a += 12) {
          final a1 = a * math.pi / 180;
          final a2 = (a + 6) * math.pi / 180;
          canvas.drawPath(
            Path()
              ..moveTo(o.dx, o.dy)
              ..lineTo(o.dx + len * math.cos(a1), o.dy + len * math.sin(a1))
              ..lineTo(o.dx + len * math.cos(a2), o.dy + len * math.sin(a2))
              ..close(),
            ray,
          );
        }
      case 'marun':
        _fill(
          canvas,
          rect,
          _linear(rect, 135, const [Color(0xFF5E1020), Color(0xFF932236)]),
        );
        _fill(
          canvas,
          rect,
          _linear(
            rect,
            135,
            const [
              Color(0x00FFFFFF),
              Color(0x14FFFFFF),
              Color(0x14FFFFFF),
              Color(0x00FFFFFF),
            ],
            const [0.55, 0.55, 0.7, 0.7],
          ),
        );
      case 'holo':
        _fill(
          canvas,
          rect,
          _linear(
            rect,
            120,
            const [Color(0xFF3A2E6E), Color(0xFF2B6E7A), Color(0xFF6E2E5A)],
            const [0, 0.5, 1],
          ),
        );
        _fill(
          canvas,
          rect,
          _linear(
            rect,
            115,
            const [Color(0x00FFFFFF), Color(0x2EFFFFFF), Color(0x00FFFFFF)],
            const [0.3, 0.45, 0.6],
          ),
        );
      case 'ombak':
        canvas.drawRect(rect, Paint()..color = const Color(0xFF0E4D6E));
        final band = Paint()..color = const Color(0xFF16648A);
        final base = Paint()..color = const Color(0xFF0E4D6E);
        final step = 16 * k;
        final maxR = math.sqrt(w * w + h * h);
        final center = Offset(0, h);
        for (
          var r = maxR - maxR % (2 * step) + 2 * step;
          r > 0;
          r -= 2 * step
        ) {
          canvas.drawCircle(center, r, band);
          canvas.drawCircle(center, r - step, base);
        }
      case 'batik':
        canvas.drawRect(rect, Paint()..color = const Color(0xFF6E3418));
        final big = Paint()..color = const Color(0x59FFECC8);
        final small = Paint()..color = const Color(0x38FFECC8);
        final cell = 26 * k;
        for (var y = 0.0; y < h; y += cell) {
          for (var x = 0.0; x < w; x += cell) {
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
      case 'parang':
        canvas.drawRect(rect, Paint()..color = const Color(0xFF5B2A12));
        final mid = Paint()
          ..color = const Color(0xFF7A3F1C)
          ..strokeWidth = 4 * k;
        final thin = Paint()
          ..color = const Color(0xFF8C5A26)
          ..strokeWidth = 2 * k;
        final period = 24 * k * math.sqrt2;
        for (var x = -h; x < w + h; x += period) {
          canvas.drawLine(Offset(x, h), Offset(x + h, 0), mid);
          canvas.drawLine(
            Offset(x + period * 0.6, h),
            Offset(x + period * 0.6 + h, 0),
            thin,
          );
        }
      case 'kawung':
        canvas.drawRect(rect, Paint()..color = const Color(0xFF1F2A44));
        final petal = Paint()..color = const Color(0x33F0DCAA);
        final cell = 24 * k;
        for (var y = 0.0; y < h + cell; y += cell) {
          for (var x = 0.0; x < w + cell; x += cell) {
            canvas.drawCircle(Offset(x + cell / 2, y), 7 * k, petal);
            canvas.drawCircle(Offset(x, y + cell / 2), 7 * k, petal);
          }
        }
      case 'neon':
        canvas.drawRect(rect, Paint()..color = const Color(0xFF0D0F14));
        void glow(Offset a, Offset b, Color color) {
          canvas.drawLine(
            a,
            b,
            Paint()
              ..color = color.withValues(alpha: 0.35)
              ..strokeWidth = 6 * k
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * k),
          );
          canvas.drawLine(
            a,
            b,
            Paint()
              ..color = color
              ..strokeWidth = 1.6 * k,
          );
        }
        glow(Offset(0, h * 0.95), Offset(w, h * 0.52), const Color(0x992DD4BF));
        glow(Offset(0, h * 1.1), Offset(w, h * 0.67), const Color(0x8CF472B6));
      default: // senja
        _fill(
          canvas,
          rect,
          _linear(
            rect,
            170,
            const [Color(0xFFE39A55), Color(0xFFC85E3C), Color(0xFF5A2F59)],
            const [0, 0.45, 1],
          ),
        );
    }
    canvas.restore();
    if (WalletCover.hasChip(key)) _paintChip(canvas, k);
  }

  /// Chip kontak dan simbol nirkontak (dekorasi, bukan logo).
  static void _paintChip(Canvas canvas, double k) {
    final chip = RRect.fromRectAndRadius(
      Rect.fromLTWH(22 * k, 88 * k, 46 * k, 34 * k),
      Radius.circular(6 * k),
    );
    canvas.drawRRect(
      chip,
      Paint()
        ..shader = ui.Gradient.linear(
          chip.outerRect.topLeft,
          chip.outerRect.bottomRight,
          const [Color(0xFFF0D48A), Color(0xFFB98E3A)],
        ),
    );
    final line = Paint()
      ..color = const Color(0x735A3C0A)
      ..strokeWidth = 2 * k;
    canvas.drawLine(Offset(22 * k, 105 * k), Offset(68 * k, 105 * k), line);
    canvas.drawLine(Offset(45 * k, 88 * k), Offset(45 * k, 122 * k), line);
    final wave = Paint()
      ..color = const Color(0xD9FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2 * k;
    final c = Offset(80 * k, 105 * k);
    for (final r in [5.0, 10.0, 15.0]) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * k),
        -math.pi / 4,
        math.pi / 2,
        false,
        wave,
      );
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => old.key != key;
}
