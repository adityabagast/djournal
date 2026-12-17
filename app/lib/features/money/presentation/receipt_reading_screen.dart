import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../../providers.dart';
import '../domain/receipt_parser.dart';

/// Layar "Membaca struk": menampilkan fotonya selagi teksnya dibaca, lalu
/// menandai total yang ditemukan. Hasilnya null kalau dibatalkan.
class ReceiptReadingScreen extends ConsumerStatefulWidget {
  const ReceiptReadingScreen({super.key, required this.path});

  final String path;

  static Future<ReceiptScan?> open(BuildContext context, String path) =>
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ReceiptReadingScreen(path: path)),
      );

  @override
  ConsumerState<ReceiptReadingScreen> createState() =>
      _ReceiptReadingScreenState();
}

class _ReceiptReadingScreenState extends ConsumerState<ReceiptReadingScreen>
    with SingleTickerProviderStateMixin {
  /// Garis pindai yang naik-turun selama struk dibaca (R.15).
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  ui.Image? _image;

  /// Piksel gambar asli per piksel gambar yang ditampilkan.
  double _scale = 1;
  ReceiptScan? _scan;

  @override
  void initState() {
    super.initState();
    _loadImage();
    _read();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _sweep.value = 0.5;
      } else {
        _sweep.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _image?.dispose();
    _sweep.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    final lines = await ref.read(receiptScanServiceProvider).read(widget.path);
    if (!mounted) return;
    final scan = parseReceipt(lines, now: DateTime.now());
    setState(() => _scan = scan);
    _sweep.stop();
    // Beri waktu melihat total yang ditandai.
    await Future<void>.delayed(AppMotion.long);
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    Navigator.of(context).pop(scan);
  }

  Future<void> _loadImage() async {
    try {
      var longSide = 1;
      final codec = await ui.instantiateImageCodecWithSize(
        await ui.ImmutableBuffer.fromFilePath(widget.path),
        getTargetSize: (w, h) {
          longSide = math.max(w, h);
          return w >= h
              ? ui.TargetImageSize(width: math.min(w, 1400))
              : ui.TargetImageSize(height: math.min(h, 1400));
        },
      );
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      if (!mounted) return image.dispose();
      setState(() {
        _image = image;
        _scale = longSide / math.max(image.width, image.height);
      });
    } on Exception {
      // Gambar tidak bisa ditampilkan; pembacaan teks tetap jalan.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        titleSpacing: 0,
        title: Text(l.receiptReading),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.sm,
            AppSpace.xl,
            AppSpace.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CustomPaint(
                  foregroundPainter: _ScanFramePainter(
                    color: c.onPrimarySoft,
                    sweep: _scan == null ? _sweep : null,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpace.xxxl),
                    decoration: BoxDecoration(
                      color: c.track,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                    ),
                    child: ExcludeSemantics(child: _photo(c)),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              // Bisa digulir supaya muat di layar pendek atau font besar.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          l.receiptReadingStep,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: AppFontSize.bodyLg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      LinearProgressIndicator(
                        value: _scan == null ? null : 1,
                        minHeight: 6,
                        color: c.primary,
                        backgroundColor: c.track,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Text(
                        l.receiptOnDevice,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: AppFontSize.meta,
                          color: c.muted,
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: const StadiumBorder(),
                          backgroundColor: c.surface,
                          side: BorderSide(color: c.line),
                          foregroundColor: c.ink,
                        ),
                        child: Text(l.cancel),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photo(AppPalette c) {
    final image = _image;
    if (image == null) {
      return Center(
        child: Icon(Icons.receipt_long_rounded, size: 48, color: c.muted),
      );
    }
    Rect? mark;
    for (final line in _scan?.choices.firstOrNull?.lines ?? <ReceiptLine>[]) {
      final r = Rect.fromLTRB(
        line.left / _scale,
        line.top / _scale,
        line.right / _scale,
        line.bottom / _scale,
      );
      mark = mark?.expandToInclude(r) ?? r;
    }
    return FittedBox(
      child: CustomPaint(
        foregroundPainter: mark == null ? null : _MarkPainter(mark, c.primary),
        child: RawImage(
          image: image,
          width: image.width.toDouble(),
          height: image.height.toDouble(),
        ),
      ),
    );
  }
}

/// Kotak di sekeliling total, setebal teksnya supaya terlihat di foto besar.
class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.rect, this.color);

  final Rect rect;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = rect.height;
    final box = RRect.fromRectAndRadius(
      rect.inflate(unit * 0.35),
      Radius.circular(unit * 0.4),
    );
    canvas
      ..drawRRect(box, Paint()..color = color.withValues(alpha: 0.18))
      ..drawRRect(
        box,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2, unit * 0.12),
      );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.rect != rect || old.color != color;
}

/// Empat sudut bingkai pindai + garis pindai yang bergerak (R.15).
class _ScanFramePainter extends CustomPainter {
  _ScanFramePainter({required this.color, this.sweep}) : super(repaint: sweep);

  final Color color;

  /// null = struk sudah terbaca; garis pindai disembunyikan.
  final Animation<double>? sweep;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = AppSpace.lg;
    const arm = 22.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final r = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    for (final (corner, dx, dy) in [
      (r.topLeft, 1.0, 1.0),
      (r.topRight, -1.0, 1.0),
      (r.bottomLeft, 1.0, -1.0),
      (r.bottomRight, -1.0, -1.0),
    ]) {
      canvas
        ..drawLine(corner, corner.translate(arm * dx, 0), paint)
        ..drawLine(corner, corner.translate(0, arm * dy), paint);
    }
    if (sweep case final s?) {
      final y = r.top + AppSpace.lg + (r.height - AppSpace.xxxl) * s.value;
      canvas.drawLine(
        Offset(r.left + AppSpace.sm, y),
        Offset(r.right - AppSpace.sm, y),
        paint..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(_ScanFramePainter old) =>
      old.color != color || old.sweep != sweep;
}
