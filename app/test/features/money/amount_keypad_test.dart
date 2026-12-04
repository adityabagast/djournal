import 'package:djournal/core/theme.dart';
import 'package:djournal/features/money/domain/amount_expression.dart';
import 'package:djournal/features/money/presentation/amount_keypad.dart';
import 'package:djournal/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('keypad menghitung dan Selesai meringkas hasilnya', (
    tester,
  ) async {
    var expr = const AmountExpression();
    var open = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: const Locale('id'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: AmountDisplay(
              expression: expr,
              active: open,
              showError: false,
              color: null,
              onTap: () => setState(() => open = true),
            ),
            bottomNavigationBar: open
                ? AmountKeypad(
                    expression: expr,
                    onKey: (k) => setState(() => expr = expr.press(k)),
                    onDone: () => setState(() {
                      expr = expr.collapse();
                      open = false;
                    }),
                  )
                : null,
          ),
        ),
      ),
    );

    for (final k in ['2', '5']) {
      await tester.tap(find.text(k));
    }
    await tester.tap(find.bySemanticsLabel('Tiga nol'));
    await tester.tap(find.bySemanticsLabel('Tambah'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('0'));
    await tester.tap(find.bySemanticsLabel('Tiga nol'));
    await tester.pump();
    expect(find.text('25.000 + 20.000'), findsOneWidget);
    expect(find.text('Rp 45.000'), findsOneWidget);

    await tester.tap(find.text('Selesai'));
    await tester.pump();
    expect(expr.tokens, ['45000']);
    expect(find.text('Selesai'), findsNothing);

    // Buka lagi; keyboard fisik juga bisa dipakai (desktop).
    await tester.tap(find.text('Rp 45.000'));
    await tester.pump();
    await tester.sendKeyEvent(
      LogicalKeyboardKey.numpadMultiply,
      character: '*',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2, character: '2');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(expr.tokens, ['90000']);
  });

  testWidgets('hasil minus ditandai dan tidak bisa diselesaikan', (
    tester,
  ) async {
    var expr = const AmountExpression(['5', '−', '8']);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: const Locale('id'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: AmountDisplay(
            expression: expr,
            active: true,
            showError: false,
            color: null,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.text('Hasil tidak boleh minus'), findsOneWidget);
    expect(find.text('−Rp 3'), findsOneWidget);
    expect(expr.collapse().tokens, expr.tokens);
  });
}
