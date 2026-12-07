import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/storage/settings_repository.dart';
import '../domain/wallet_cover.dart';

/// Pengaturan kartu dompet yang hanya ada di HP ini (foto kartu, samaran,
/// sembunyikan saldo). Disimpan di pengaturan lokal, tidak disinkronkan
/// dan tidak ikut backup.
class WalletCardRepository {
  WalletCardRepository(this._settings);

  final SettingsRepository _settings;

  static String _key(String walletId) => 'wallet_card.$walletId';

  Stream<WalletCardLook> watchLook(String walletId) =>
      _settings.watch(_key(walletId)).map(_parse);

  static WalletCardLook _parse(String? raw) {
    if (raw == null || raw.isEmpty) return const WalletCardLook();
    try {
      final j = jsonDecode(raw);
      return j is Map<String, dynamic>
          ? WalletCardLook.fromJson(j)
          : const WalletCardLook();
    } on FormatException {
      return const WalletCardLook();
    }
  }

  /// Simpan [look]. Foto lama yang tidak dipakai lagi ([previous]) dihapus.
  Future<void> saveLook(
    String walletId,
    WalletCardLook look, {
    WalletCardLook? previous,
  }) async {
    await _settings.set(_key(walletId), jsonEncode(look.toJson()));
    if (previous?.imagePath case final old? when old != look.imagePath) {
      await deleteImage(old);
    }
  }

  static const _tipKey = 'wallet_card_tip_off';

  /// Petunjuk "Buat kartunya mirip aslinya" di layar Dompet sudah ditutup.
  Stream<bool> watchTipHidden() =>
      _settings.watch(_tipKey).map((v) => v == '1');

  Future<void> hideTip() => _settings.set(_tipKey, '1');

  /// Hapus pengaturan dan foto kartu (mis. saat dompet dihapus).
  Future<void> forget(String walletId, WalletCardLook? look) async {
    await _settings.remove(_key(walletId));
    await deleteImage(look?.imagePath);
  }

  /// Hapus file foto kartu. Hanya file simpanan app (`att_…`) yang dihapus.
  Future<void> deleteImage(String? path) async {
    if (path == null || !p.basename(path).startsWith('att_')) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}
