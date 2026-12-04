/// Ekspresi nominal dari keypad kalkulator: bilangan bulat dengan
/// `+ − × ÷`. Kali dan bagi dihitung dulu; hasil bagi dibulatkan ke rupiah
/// terdekat. Hitungan memakai [BigInt] supaya perkalian besar tidak meluap.
class AmountExpression {
  const AmountExpression([this.tokens = const []]);

  /// Ekspresi berisi satu angka (untuk mengubah transaksi lama).
  factory AmountExpression.of(int amount) =>
      AmountExpression(amount > 0 ? [amount.toString()] : const []);

  static const plus = '+';
  static const minus = '−';
  static const times = '×';
  static const divide = '÷';
  static const operators = [plus, minus, times, divide];

  /// Digit maksimal per angka (Rp 999 miliar).
  static const maxDigits = 12;

  /// Nominal terbesar yang boleh disimpan.
  static final maxAmount = BigInt.from(999999999999);

  /// Angka (string digit) dan operator berselang-seling.
  final List<String> tokens;

  static bool isOperator(String t) => operators.contains(t);

  bool get isEmpty => tokens.isEmpty;
  bool get hasOperator => tokens.any(isOperator);

  /// Hasil hitungan; operator di akhir diabaikan.
  BigInt get exact {
    final xs = [...tokens];
    if (xs.isNotEmpty && isOperator(xs.last)) xs.removeLast();
    if (xs.isEmpty) return BigInt.zero;
    // Tahap 1: kali/bagi, tahap 2: tambah/kurang.
    final terms = <BigInt>[BigInt.parse(xs[0])];
    final signs = <String>[];
    for (var i = 1; i + 1 < xs.length; i += 2) {
      final op = xs[i];
      final v = BigInt.parse(xs[i + 1]);
      if (op == times) {
        terms[terms.length - 1] *= v;
      } else if (op == divide) {
        final a = terms.last;
        // Bulat ke terdekat, .5 ke atas (suku selalu ≥ 0).
        terms[terms.length - 1] = v == BigInt.zero
            ? BigInt.zero
            : (a * BigInt.two + v) ~/ (v * BigInt.two);
      } else {
        signs.add(op);
        terms.add(v);
      }
    }
    var r = terms.first;
    for (var i = 0; i < signs.length; i++) {
      r = signs[i] == plus ? r + terms[i + 1] : r - terms[i + 1];
    }
    return r;
  }

  bool get isNegative => exact < BigInt.zero;
  bool get isTooLarge => exact > maxAmount;
  bool get isValid => !isNegative && !isTooLarge;

  /// Nominal siap simpan; 0 kalau hasilnya tidak sah.
  int get amount => isValid ? exact.toInt() : 0;

  /// Tombol keypad: digit, `000`, operator, `del`, `C`, `=`.
  AmountExpression press(String key) {
    final t = [...tokens];
    final last = t.isEmpty ? null : t.last;
    if (RegExp(r'^\d+$').hasMatch(key)) {
      final zeroKey = key == '000';
      if (last == null || isOperator(last)) {
        t.add(zeroKey ? '0' : key);
      } else if (last == '0') {
        t[t.length - 1] = zeroKey ? '0' : key;
      } else if ((last + key).length <= maxDigits) {
        t[t.length - 1] = last + key;
      }
      return AmountExpression(t);
    }
    if (isOperator(key)) {
      if (last == null) return this;
      if (isOperator(last)) {
        t[t.length - 1] = key;
      } else {
        t.add(key);
      }
      return AmountExpression(t);
    }
    switch (key) {
      case 'del':
        if (last == null) return this;
        if (isOperator(last) || last.length <= 1) {
          t.removeLast();
        } else {
          t[t.length - 1] = last.substring(0, last.length - 1);
        }
        return AmountExpression(t);
      case 'C':
        return const AmountExpression();
      case '=':
        return collapse();
    }
    return this;
  }

  /// Ganti ekspresi dengan hasilnya. Tidak berubah kalau hasilnya tidak sah.
  AmountExpression collapse() {
    if (!isValid) return this;
    return AmountExpression.of(amount);
  }
}
