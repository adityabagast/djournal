import 'package:flutter/material.dart';

import '../tokens.dart';

/// Mengecil sedikit selama ditekan.
///
/// [builder] menerima fungsi untuk melaporkan sedang ditekan atau tidak,
/// mis. langsung dipasang ke `InkWell.onHighlightChanged`. Untuk elemen tanpa
/// InkWell pakai [PressTap].
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.builder});

  final Widget Function(ValueChanged<bool> onPressedChanged) builder;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool down) {
    if (mounted && down != _down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _down ? AppMotion.pressScale : 1,
    duration: AppMotion.press,
    curve: Curves.easeOut,
    child: widget.builder(_set),
  );
}

/// [PressScale] dengan ketukan biasa, tanpa efek riak.
class PressTap extends StatelessWidget {
  const PressTap({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => PressScale(
    builder: (press) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => press(true),
      onTapCancel: () => press(false),
      onTapUp: (_) => press(false),
      onTap: onTap,
      child: child,
    ),
  );
}
