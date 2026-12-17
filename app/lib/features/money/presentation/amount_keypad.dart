import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/controls.dart';
import '../domain/amount_expression.dart';

/// Kotak nominal: baris ekspresi kecil di atas, hasil besar di bawah.
/// Ketuk untuk membuka [AmountKeypad].
class AmountDisplay extends StatelessWidget {
  const AmountDisplay({
    super.key,
    required this.expression,
    required this.active,
    required this.showError,
    required this.color,
    required this.onTap,
  });

  final AmountExpression expression;
  final bool active;

  /// Nominal kosong saat simpan.
  final bool showError;
  final Color? color;
  final VoidCallback onTap;

  static String format(AmountExpression e) => e.tokens
      .map(
        (x) =>
            AmountExpression.isOperator(x) ? ' $x ' : thousands(int.parse(x)),
      )
      .join();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final c = context.colors;
    final e = expression;
    final value = e.exact;
    final negative = e.isNegative;
    final shown = negative ? -value : value;
    final resultText =
        '${negative ? '−' : ''}Rp ${e.isTooLarge ? thousands(AmountExpression.maxAmount.toInt()) : thousands(shown.toInt())}';
    final error = negative
        ? l.amountNegative
        : e.isTooLarge
        ? l.amountTooLarge
        : showError
        ? l.amountRequired
        : null;
    final line = e.hasOperator
        ? format(e)
        : active && e.isEmpty
        ? l.amountTypeHint
        : active
        ? ''
        : l.amountTapHint;
    // Nominal besar tanpa kotak (R.11/R.12); warna sesuai jenis transaksi.
    return Semantics(
      button: true,
      label: l.amountFieldLabel('${negative ? '−' : ''}${thousands(e.amount)}'),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.xs,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FitText(
                  resultText,
                  alignment: Alignment.center,
                  style: t.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: active ? 40 : 36,
                    height: 1.2,
                    color: negative ? c.expense : (color ?? c.ink),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (line.isNotEmpty)
                  Text(
                    line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall?.copyWith(
                      color: c.muted,
                      fontSize: AppFontSize.meta,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                if (error != null)
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: t.bodySmall?.copyWith(color: c.expense),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keypad kalkulator di bawah layar, pengganti keyboard sistem.
/// Di desktop juga menerima ketikan dari keyboard fisik.
class AmountKeypad extends StatelessWidget {
  const AmountKeypad({
    super.key,
    required this.expression,
    required this.onKey,
    required this.onDone,
    this.onSave,
  });

  final AmountExpression expression;
  final ValueChanged<String> onKey;

  /// Tutup keypad ("Detail" / "Selesai").
  final VoidCallback onDone;

  /// Simpan langsung dari keypad (R.11). null = tombol besar "Selesai".
  final VoidCallback? onSave;

  KeyEventResult _onKeyEvent(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.backspace) {
      onKey('del');
    } else if (k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.numpadEnter) {
      expression.hasOperator ? onKey('=') : onDone();
    } else if (k == LogicalKeyboardKey.escape) {
      onDone();
    } else {
      final ch = event.character;
      const map = {
        '+': AmountExpression.plus,
        '-': AmountExpression.minus,
        '*': AmountExpression.times,
        'x': AmountExpression.times,
        'X': AmountExpression.times,
        '/': AmountExpression.divide,
        '=': '=',
      };
      if (ch == null) return KeyEventResult.ignored;
      if (RegExp(r'^\d$').hasMatch(ch)) {
        onKey(ch);
      } else if (map[ch] case final key?) {
        onKey(key);
      } else {
        return KeyEventResult.ignored;
      }
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final c = context.colors;
    final e = expression;
    // HP miring / layar pendek: tombol lebih rendah, tanpa pegangan.
    final short = MediaQuery.sizeOf(context).height < 500;

    Widget key(
      String k, {
      String? text,
      String? label,
      _KeyKind kind = _KeyKind.digit,
      int flex = 1,
      IconData? icon,
    }) {
      final (bg, fg) = switch (kind) {
        _KeyKind.digit => (c.subtle, c.ink),
        _KeyKind.op => (c.primarySoft, c.onPrimarySoft),
        _KeyKind.fn => (c.subtle, c.muted),
        _KeyKind.done => (c.primary, c.onPrimary),
      };
      final big = kind == _KeyKind.digit || kind == _KeyKind.op;
      return Expanded(
        flex: flex,
        child: Semantics(
          button: true,
          label: label ?? text ?? k,
          excludeSemantics: true,
          child: Material(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: () => switch (k) {
                'ok' => onDone(),
                'save' => onSave!(),
                _ => onKey(k),
              },
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: short ? 40 : 52),
                child: Center(
                  child: icon != null
                      ? Icon(icon, size: 22, color: fg)
                      : FitText(
                          text ?? k,
                          alignment: Alignment.center,
                          style: t.titleLarge?.copyWith(
                            color: fg,
                            fontSize: big ? 20 : AppFontSize.bodyLg,
                            fontWeight: big ? FontWeight.w500 : FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget row(List<Widget> keys) => Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: Row(
        children: [
          for (var i = 0; i < keys.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpace.sm),
            keys[i],
          ],
        ],
      ),
    );

    final hint = e.hasOperator && e.isValid ? '= ${thousands(e.amount)}' : '';

    return Focus(
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      child: Semantics(
        container: true,
        label: l.keypadLabel,
        child: Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
            boxShadow: bottomPanelShadow(c),
          ),
          padding: EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.sm,
            AppSpace.lg,
            AppSpace.lg + MediaQuery.paddingOf(context).bottom,
          ),
          child: SafeArea(
            top: false,
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!short) ...[
                  const SheetHandle(),
                  const SizedBox(height: AppSpace.sm),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hint.isEmpty ? l.keypadHint : hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(
                          color: c.muted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (onSave != null)
                      Pill(
                        l.keypadDetail,
                        icon: Icons.keyboard_arrow_up_rounded,
                        background: c.primarySoft,
                        foreground: c.onPrimarySoft,
                        onTap: onDone,
                      ),
                  ],
                ),
                row([
                  key('7'),
                  key('8'),
                  key('9'),
                  key(
                    AmountExpression.divide,
                    label: l.keyDivide,
                    kind: _KeyKind.op,
                  ),
                ]),
                row([
                  key('4'),
                  key('5'),
                  key('6'),
                  key(
                    AmountExpression.times,
                    label: l.keyTimes,
                    kind: _KeyKind.op,
                  ),
                ]),
                row([
                  key('1'),
                  key('2'),
                  key('3'),
                  key(
                    AmountExpression.minus,
                    label: l.keyMinus,
                    kind: _KeyKind.op,
                  ),
                ]),
                row([
                  key('000', label: l.keyTripleZero, kind: _KeyKind.fn),
                  key('0'),
                  key(
                    'del',
                    label: l.keyDelete,
                    kind: _KeyKind.fn,
                    icon: Icons.backspace_outlined,
                  ),
                  key(
                    AmountExpression.plus,
                    label: l.keyPlus,
                    kind: _KeyKind.op,
                  ),
                ]),
                row([
                  key('C', label: l.keyClear, kind: _KeyKind.fn),
                  key('=', label: l.keyEquals, kind: _KeyKind.op),
                  if (onSave != null)
                    key('save', text: l.save, kind: _KeyKind.done, flex: 2)
                  else
                    key('ok', text: l.keypadDone, kind: _KeyKind.done, flex: 2),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _KeyKind { digit, op, fn, done }
