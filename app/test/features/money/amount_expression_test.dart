import 'package:flutter_test/flutter_test.dart';
import 'package:djournal/features/money/domain/amount_expression.dart';

AmountExpression typed(List<String> keys) =>
    keys.fold(const AmountExpression(), (e, k) => e.press(k));

void main() {
  test('kali dan bagi dihitung dulu', () {
    expect(typed(['2', '5', '000', '+', '2', '0', '000']).amount, 45000);
    expect(typed(['1', '0', '+', '2', '×', '3']).amount, 16);
    expect(typed(['9', '0', '000', '÷', '4']).amount, 22500);
    expect(typed(['1', '0', '0', '−', '2', '0', '×', '2']).amount, 60);
  });

  test('hasil bagi dibulatkan ke rupiah terdekat', () {
    expect(typed(['1', '0', '÷', '3']).amount, 3);
    expect(typed(['5', '÷', '2']).amount, 3);
    expect(typed(['5', '÷', '0']).amount, 0);
  });

  test('operator di akhir diabaikan, operator ganda diganti', () {
    final e = typed(['5', '0', '+', '×', '2', '−']);
    expect(e.tokens, ['50', '×', '2', '−']);
    expect(e.amount, 100);
  });

  test('hasil minus tidak sah dan tidak bisa diringkas', () {
    final e = typed(['5', '−', '8']);
    expect(e.isNegative, isTrue);
    expect(e.amount, 0);
    expect(e.press('=').tokens, e.tokens);
  });

  test('maksimal 12 digit per angka dan perkalian besar ditandai', () {
    final big = typed(List.filled(14, '9'));
    expect(big.tokens.single.length, 12);
    final huge = typed([...List.filled(12, '9'), '×', '9', '9']);
    expect(huge.isTooLarge, isTrue);
    expect(huge.amount, 0);
  });

  test('nol di depan, hapus satu, hapus semua, sama dengan', () {
    expect(typed(['0', '0', '7']).tokens, ['7']);
    expect(typed(['000']).tokens, ['0']);
    expect(typed(['1', '2', 'del']).tokens, ['1']);
    expect(typed(['1', '+', 'del']).tokens, ['1']);
    expect(typed(['1', '+', '2', 'C']).isEmpty, isTrue);
    expect(typed(['2', '×', '3', '=']).tokens, ['6']);
    expect(typed(['+']).isEmpty, isTrue);
    expect(AmountExpression.of(0).isEmpty, isTrue);
    expect(AmountExpression.of(15000).tokens, ['15000']);
  });
}
