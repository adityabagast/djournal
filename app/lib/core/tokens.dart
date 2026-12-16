/// Token desain Nyawtat: spasi, radius, ukuran font, dan durasi animasi.
///
/// Skala Fase 2 (disetujui di design canvas, artboard "00 Usulan token
/// Fase 2"). Pakai token ini, bukan angka langsung. Angka di luar skala
/// hanya untuk ukuran elemen (lebar ikon, tinggi tombol), bukan jarak.
///
/// Warna ada di [AppPalette] (`theme.dart`), bukan di sini.
library;

import 'package:flutter/animation.dart';

/// Jarak: padding, margin, dan celah `SizedBox`. Kelipatan 4 (kecuali [xxs]).
abstract final class AppSpace {
  /// Garis rambut: jarak judul–subjudul yang sangat rapat.
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;

  /// Tepi layar.
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}

/// Radius sudut untuk `BorderRadius.circular` / `Radius.circular`.
abstract final class AppRadius {
  static const xs = 4.0;
  static const sm = 8.0;

  /// Input, ikon kategori.
  static const md = 12.0;
  static const lg = 16.0;

  /// Kartu, bottom sheet (sudut atas).
  static const xl = 24.0;

  /// Bentuk kapsul penuh: tombol, chip, dock, pegangan sheet.
  static const pill = 999.0;
}

/// Ukuran font (Poppins).
abstract final class AppFontSize {
  /// Label kecil, badge, keterangan grafik.
  static const caption = 11.0;

  /// Meta: kategori · dompet · jam.
  static const meta = 12.0;
  static const body = 13.0;
  static const bodyLg = 14.0;

  /// Judul kartu.
  static const title = 16.0;

  /// Judul sheet.
  static const heading = 18.0;
  static const display = 22.0;
}

/// Durasi animasi.
abstract final class AppMotion {
  /// Transisi kecil: ganti state, fade, warna.
  static const short = Duration(milliseconds: 200);

  /// Pindah halaman di dalam kartu (geser).
  static const page = Duration(milliseconds: 300);

  /// Panel yang muncul/hilang (keypad, bilah bawah).
  static const medium = Duration(milliseconds: 350);

  /// Bottom sheet dan isi yang terisi (bar progres).
  static const long = Duration(milliseconds: 450);

  /// Umpan balik instan: pindah tab, dock, pilihan segmen.
  static const instant = Duration(milliseconds: 100);

  /// Tombol ditekan: mengecil ke [pressScale].
  static const press = Duration(milliseconds: 150);
  static const pressScale = 0.96;

  /// Kurva bawaan: cepat di awal, berhenti pelan (Material 3 standard).
  static const curve = Cubic(0.2, 0, 0, 1);

  /// Elemen masuk layar (Material 3 emphasized decelerate).
  static const enter = Cubic(0.05, 0.7, 0.1, 1);

  /// Elemen keluar layar (Material 3 emphasized accelerate).
  static const exit = Cubic(0.3, 0, 0.8, 0.15);
}
