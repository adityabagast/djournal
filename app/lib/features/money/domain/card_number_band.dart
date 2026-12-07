import 'dart:math' as math;

import 'wallet_cover.dart';

/// Satu baris teks hasil OCR dengan posisi vertikalnya (piksel gambar).
class OcrLine {
  const OcrLine(this.text, this.top, this.bottom);

  final String text;
  final double top;
  final double bottom;
}

/// Tinggi pita samaran relatif terhadap tinggi kartu (32 px di kartu ±221 px).
const cardBlurBandFraction = 0.145;

/// Rasio kartu bank (ISO/IEC 7810 ID-1).
const cardAspect = 1.586;

/// Baris yang tampak seperti nomor kartu: minimal 12 angka/karakter samaran,
/// hanya berisi angka, spasi, tanda hubung, atau `*`/`•`/`x`.
bool looksLikeCardNumber(String text) {
  final t = text.trim();
  if (!RegExp(r'^[0-9\s\-*•xX]+$').hasMatch(t)) return false;
  final digits = RegExp(r'[0-9]').allMatches(t).length;
  final marks = RegExp(r'[0-9*•xX]').allMatches(t).length;
  return digits >= 4 && marks >= 12;
}

/// Posisi atas pita samaran ([WalletCardLook.blurY]) supaya menutup baris
/// nomor kartu di foto [imageW]×[imageH], atau null kalau tidak ditemukan.
///
/// Foto ditampilkan `BoxFit.cover` di kartu dengan [posY] dan [zoom] bawaan
/// editor, jadi posisi di foto dipetakan ke posisi di kartu.
double? cardNumberBandY(
  List<OcrLine> lines, {
  required double imageW,
  required double imageH,
  double posY = 0.5,
}) {
  if (imageW <= 0 || imageH <= 0) return null;
  OcrLine? best;
  for (final l in lines) {
    if (!looksLikeCardNumber(l.text)) continue;
    // Pilih baris paling tinggi (huruf terbesar) bila ada lebih dari satu.
    if (best == null || l.bottom - l.top > best.bottom - best.top) best = l;
  }
  if (best == null) return null;

  // Bagian foto yang tampak di kartu (BoxFit.cover).
  final visibleH = math.min(imageH, imageW / cardAspect);
  final offset = (imageH - visibleH) * posY;
  final center = ((best.top + best.bottom) / 2 - offset) / visibleH;
  if (center < 0 || center > 1) return null;
  return (center - cardBlurBandFraction / 2).clamp(0.05, 0.85);
}
