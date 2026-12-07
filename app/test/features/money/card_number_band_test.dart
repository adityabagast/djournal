import 'package:djournal/features/money/domain/card_number_band.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mengenali baris nomor kartu, termasuk yang disamarkan', () {
    expect(looksLikeCardNumber('4821 7730 1956 0042'), isTrue);
    expect(looksLikeCardNumber('4821-7730-1956-0042'), isTrue);
    expect(looksLikeCardNumber('**** **** **** 0042'), isTrue);
    expect(looksLikeCardNumber('09/29'), isFalse);
    expect(looksLikeCardNumber('NAMA KAMU'), isFalse);
    expect(looksLikeCardNumber('Rp 4.250.000'), isFalse);
  });

  test('pita samaran menutup baris nomor di foto seukuran kartu', () {
    // Foto 1586 × 1000 (rasio kartu): nomor di 620–700 → tengah 0,66.
    final y = cardNumberBandY(
      const [
        OcrLine('BANK KAMU', 60, 120),
        OcrLine('4821 7730 1956 0042', 620, 700),
        OcrLine('NAMA KAMU 09/29', 850, 900),
      ],
      imageW: 1586,
      imageH: 1000,
    );
    expect(y, closeTo(0.66 - cardBlurBandFraction / 2, 0.001));
  });

  test(
    'foto lebih tinggi dari kartu: posisi dipetakan ke bagian yang tampak',
    () {
      // 1586 × 1400: yang tampak 1000 px di tengah (mulai 200).
      final y = cardNumberBandY(
        const [OcrLine('4821 7730 1956 0042', 820, 900)],
        imageW: 1586,
        imageH: 1400,
      );
      expect(y, closeTo(0.66 - cardBlurBandFraction / 2, 0.001));
    },
  );

  test('tanpa nomor atau di luar bagian yang tampak: null', () {
    expect(
      cardNumberBandY(
        const [OcrLine('BANK KAMU', 60, 120)],
        imageW: 1586,
        imageH: 1000,
      ),
      isNull,
    );
    expect(
      cardNumberBandY(
        const [OcrLine('4821 7730 1956 0042', 20, 90)],
        imageW: 1586,
        imageH: 1400,
      ),
      isNull,
    );
  });
}
