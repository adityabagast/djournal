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

class _ReceiptReadingScreenState extends ConsumerState<ReceiptReadingScreen> {
  ui.Image? _image;

  /// Piksel gambar asli per piksel gambar yang ditampilkan.
  double _scale = 1;
  ReceiptScan? _scan;

  @override
  void initState() {
    super.initState();
    _loadImage();
    _read();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    final lines = await ref.read(receiptScanServiceProvider).read(widget.path);
    if (!mounted) return;
    final scan = parseReceipt(lines, now: DateTime.now());
    setState(() => _scan = scan);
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
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.receiptReading,
          style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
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
                child: Container(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  decoration: BoxDecoration(
                    color: c.track,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: ExcludeSemantics(child: _photo(c)),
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
