import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../core/attachments/attachment_repository.dart';
import '../../../core/platform/platform_info.dart';
import '../domain/card_number_band.dart';

/// Hasil memindai kartu.
sealed class CardScanResult {
  const CardScanResult();
}

/// Foto kartu tersimpan di [path] (folder lampiran app).
class CardScanned extends CardScanResult {
  const CardScanned(this.path);
  final String path;
}

/// Pengguna menutup pemindai.
class CardScanCancelled extends CardScanResult {
  const CardScanCancelled();
}

/// Pemindai tidak tersedia (bukan Android, tanpa Google Play services, ...).
class CardScanUnavailable extends CardScanResult {
  const CardScanUnavailable();
}

/// Foto kartu sendiri: pindai (tepi kartu dideteksi, foto dipotong dan
/// diluruskan) dan cari baris nomor kartu untuk disamarkan. Semua diproses
/// di HP lewat ML Kit; foto tidak dikirim ke mana pun.
class CardPhotoService {
  CardPhotoService(this._attachments);

  final AttachmentRepository _attachments;

  /// Pemindai dan OCR hanya ada di Android.
  bool get canScan => PlatformInfo.isAndroid;

  Future<CardScanResult> scan() async {
    if (!canScan) return const CardScanUnavailable();
    final scanner = DocumentScanner(
      options: DocumentScannerOptions(
        mode: ScannerMode.base,
        isGalleryImport: true,
      ),
    );
    try {
      final result = await scanner.scanDocument();
      final images = result.images ?? const <String>[];
      if (images.isEmpty) return const CardScanCancelled();
      final path = await _attachments.importImageFile(images.first);
      // Hasil asli pemindai ada di cache; tidak perlu disimpan dua kali.
      final tmp = File(images.first);
      if (await tmp.exists()) await tmp.delete();
      return CardScanned(path);
    } on PlatformException catch (e) {
      final msg = '${e.message}'.toLowerCase();
      return msg.contains('cancel')
          ? const CardScanCancelled()
          : const CardScanUnavailable();
    } on MissingPluginException {
      return const CardScanUnavailable();
    } finally {
      await scanner.close();
    }
  }

  /// Posisi pita samaran untuk baris nomor kartu di foto [path], atau null
  /// kalau tidak terbaca.
  Future<double?> findNumberBand(String path) async {
    if (!canScan) return null;
    final recognizer = TextRecognizer();
    try {
      final text = await recognizer.processImage(InputImage.fromFilePath(path));
      final lines = [
        for (final b in text.blocks)
          for (final l in b.lines)
            OcrLine(l.text, l.boundingBox.top, l.boundingBox.bottom),
      ];
      if (lines.isEmpty) return null;
      var (w, h) = await _imageSize(path);
      // Ukuran mentah belum memperhitungkan rotasi EXIF, sedangkan posisi
      // OCR sudah. Kalau baris jatuh di luar tinggi gambar, tukar sisinya.
      final maxBottom = lines.map((l) => l.bottom).reduce(math.max);
      if (maxBottom > h * 1.02 && w > h) (w, h) = (h, w);
      return cardNumberBandY(lines, imageW: w.toDouble(), imageH: h.toDouble());
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    } finally {
      await recognizer.close();
    }
  }

  static Future<(int, int)> _imageSize(String path) async {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    final desc = await ui.ImageDescriptor.encoded(buffer);
    final size = (desc.width, desc.height);
    desc.dispose();
    buffer.dispose();
    return size;
  }
}
