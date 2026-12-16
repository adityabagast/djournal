import 'package:djournal/core/theme.dart';
import 'package:djournal/core/tokens.dart';
import 'package:djournal/core/widgets/press_scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mengecil saat ditekan lalu kembali', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: PressTap(
            onTap: () => taps++,
            child: const SizedBox.square(dimension: 60),
          ),
        ),
      ),
    );
    double scale() =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

    expect(scale(), 1);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressTap)),
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(scale(), AppMotion.pressScale);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(scale(), 1);
    expect(taps, 1);
  });

  test('bayangan panel dan kontrol tipis, bukan warna pekat', () {
    for (final p in [AppPalette.light, AppPalette.dark]) {
      for (final s in [
        ...controlShadow(p),
        ...floatingShadow(p),
        ...bottomPanelShadow(p),
      ]) {
        expect(s.color.a, lessThan(0.5));
      }
    }
  });
}
