import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/attachments/attachment_repository.dart';
import '../../../core/platform/platform_info.dart';
import '../domain/receipt_parser.dart';

/// Foto struk dan teksnya. Teks dibaca di HP dengan ML Kit yang ikut di dalam
/// APK; gambar tidak dikirim ke mana pun.
///
/// Gambar dari [capture], [pick], dan [takeShared] masih berukuran asli di
/// folder cache, supaya tulisan kecil tetap terbaca. Setelah dibaca, simpan
/// dengan [store] atau buang dengan [discard].
class ReceiptScanService {
  ReceiptScanService(this._attachments);

  final AttachmentRepository _attachments;

  static const _channel = MethodChannel('nyawtat/receipt');

  /// Pembaca teks hanya ada di Android.
  bool get canScan => PlatformInfo.isAndroid;

  /// Foto struk dengan pemindai (dipotong dan diluruskan otomatis); kamera
  /// biasa kalau pemindai tidak tersedia. Null = dibatalkan.
  Future<String?> capture() async {
    final scanner = DocumentScanner(
      options: DocumentScannerOptions(mode: ScannerMode.base),
    );
    try {
      final result = await scanner.scanDocument();
      return result.images?.firstOrNull;
    } on PlatformException catch (e) {
      if ('${e.message}'.toLowerCase().contains('cancel')) return null;
      return _picked(ImageSource.camera);
    } on MissingPluginException {
      return _picked(ImageSource.camera);
    } finally {
      await scanner.close();
    }
  }

  Future<String?> pick() => _picked(ImageSource.gallery);

  Future<String?> _picked(ImageSource source) async {
    try {
      return (await ImagePicker().pickImage(source: source))?.path;
    } on PlatformException catch (e) {
      // Mis. izin kamera ditolak.
      debugPrint('Gagal mengambil foto struk: ${e.code}');
      return null;
    }
  }

  /// Baris teks di gambar [path]; kosong kalau tidak ada yang terbaca.
  Future<List<ReceiptLine>> read(String path) async {
    final recognizer = TextRecognizer();
    try {
      final text = await recognizer.processImage(InputImage.fromFilePath(path));
      return [
        for (final b in text.blocks)
          for (final l in b.lines)
            ReceiptLine(
              l.text,
              left: l.boundingBox.left,
              top: l.boundingBox.top,
              right: l.boundingBox.right,
              bottom: l.boundingBox.bottom,
              angle: l.angle ?? 0,
            ),
      ];
    } on PlatformException catch (e) {
      debugPrint('Gagal membaca struk: ${e.code}');
      return const [];
    } on MissingPluginException {
      return const [];
    } finally {
      await recognizer.close();
    }
  }

  /// Simpan gambar sebagai lampiran (diperkecil dulu) dan buang aslinya.
  Future<String> store(String path) async {
    String? small;
    try {
      small = await _channel.invokeMethod<String>('shrink', path);
    } on PlatformException catch (e) {
      debugPrint('Foto struk tidak diperkecil: ${e.code}');
    } on MissingPluginException {
      // Bukan Android: simpan apa adanya.
    }
    final stored = await _attachments.importImageFile(small ?? path);
    if (small != null) await discard(small);
    await discard(path);
    return stored;
  }

  /// Hapus gambar sementara; file di luar folder cache tidak disentuh.
  Future<void> discard(String path) async {
    final cache = await getTemporaryDirectory();
    if (!p.isWithin(cache.path, path)) return;
    try {
      await File(path).delete();
    } on FileSystemException {
      // Sudah dibersihkan Android.
    }
  }

  /// Gambar yang dikirim lewat Bagikan › Nyawtat, sekali ambil.
  Future<String?> takeShared() async {
    if (!canScan) return null;
    try {
      return await _channel.invokeMethod<String>('takeShared');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// [onShared] dipanggil saat gambar dibagikan selagi app terbuka.
  void listenShared(VoidCallback? onShared) {
    if (!canScan) return;
    _channel.setMethodCallHandler(
      onShared == null
          ? null
          : (call) async {
              if (call.method == 'shared') onShared();
            },
    );
  }
}
