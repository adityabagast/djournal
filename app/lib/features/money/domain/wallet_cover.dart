/// Tampilan kartu dompet (layar Dompet bergaya kartu).
///
/// Dua bagian:
/// - [WalletCover]: warna/gradien/motif dasar, disimpan di kolom
///   `wallets.color` sehingga ikut sinkron.
/// - [WalletCardLook]: foto kartu sendiri dan pengaturan privasi, disimpan
///   di pengaturan lokal `wallet_card.<id>`. Foto tidak pernah disinkronkan.
library;

enum CoverKind { color, gradient, pattern }

class WalletCover {
  const WalletCover._(this.kind, this.key, this.colors);

  final CoverKind kind;

  /// Nama preset (`hijau`, `laut`, `kartu`, ...); untuk warna di luar preset
  /// berisi kode hex.
  final String key;

  /// ARGB: satu warna, dua warna gradien, atau warna dasar motif.
  final List<int> colors;

  static const colorPresets = <String, int>{
    'hijau': 0xFF1F5F4E,
    'biru': 0xFF1D4E89,
    'ungu': 0xFF5B3E9E,
    'merah': 0xFFA23B4F,
    'cokelat': 0xFF8A4A16,
    'arang': 0xFF2F3A45,
    'teal': 0xFF0F6464,
    'zaitun': 0xFF5A5A1E,
  };

  static const gradientPresets = <String, List<int>>{
    'hutan': [0xFF2A7A63, 0xFF0E3B30],
    'laut': [0xFF2B67AD, 0xFF0B2A52],
    'bara': [0xFFC2410C, 0xFF6E230C],
    'anggur': [0xFF7352B8, 0xFF2E1F57],
    'malam': [0xFF3B4856, 0xFF11161B],
    'mawar': [0xFFB8465D, 0xFF5E1E2C],
    'kopi': [0xFF8A5A3A, 0xFF3A2216],
    'lumut': [0xFF5F7A2E, 0xFF26330F],
  };

  /// Motif bawaan (digambar di presentation).
  static const patternPresets = <String, List<int>>{
    'kartu': [0xFF0B3D6B, 0xFF1A5F9E],
    'ombak': [0xFF0E4D6E, 0xFF16648A],
    'batik': [0xFF6E3418],
    'senja': [0xFFE39A55, 0xFFC85E3C, 0xFF5A2F59],
  };

  static WalletCover color(String key) =>
      WalletCover._(CoverKind.color, key, [colorPresets[key]!]);
  static WalletCover gradient(String key) =>
      WalletCover._(CoverKind.gradient, key, gradientPresets[key]!);
  static WalletCover pattern(String key) =>
      WalletCover._(CoverKind.pattern, key, patternPresets[key]!);

  /// Tampilan bawaan per jenis dompet kalau belum diatur.
  static WalletCover defaultFor(String walletType) => switch (walletType) {
    'bank' => gradient('laut'),
    'ewallet' => gradient('anggur'),
    'other' => color('arang'),
    _ => color('hijau'),
  };

  /// Baca nilai `wallets.color`: `#RRGGBB`, `grad:<nama>`, atau
  /// `pat:<nama>`. Nilai kosong/tidak dikenal memakai [defaultFor].
  static WalletCover parse(String? raw, String walletType) {
    final v = raw?.trim() ?? '';
    if (v.startsWith('grad:') && gradientPresets.containsKey(v.substring(5))) {
      return gradient(v.substring(5));
    }
    if (v.startsWith('pat:') && patternPresets.containsKey(v.substring(4))) {
      return pattern(v.substring(4));
    }
    if (RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(v)) {
      final argb = 0xFF000000 | int.parse(v.substring(1), radix: 16);
      final preset = colorPresets.entries
          .where((e) => e.value == argb)
          .firstOrNull;
      return WalletCover._(CoverKind.color, preset?.key ?? v.toUpperCase(), [
        argb,
      ]);
    }
    return defaultFor(walletType);
  }

  /// Nilai untuk kolom `wallets.color`.
  String encode() => switch (kind) {
    CoverKind.color =>
      '#${(colors.first & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
    CoverKind.gradient => 'grad:$key',
    CoverKind.pattern => 'pat:$key',
  };

  @override
  bool operator ==(Object other) =>
      other is WalletCover && other.kind == kind && other.key == key;

  @override
  int get hashCode => Object.hash(kind, key);
}

/// Teks yang tampil di atas kartu.
enum CardText {
  /// Nama, jenis, dan saldo.
  full,

  /// Saldo saja (gambar kartu sudah memuat logo bank).
  balance,

  /// Tanpa teks.
  none,
}

/// Pengaturan kartu yang hanya disimpan di HP ini.
class WalletCardLook {
  const WalletCardLook({
    this.imagePath,
    this.zoom = 1,
    this.posY = 0.5,
    this.text = CardText.full,
    this.blur = false,
    this.blurY = 0.52,
    this.hideBalance = false,
  });

  /// Foto kartu sendiri (path lokal); null = pakai [WalletCover].
  final String? imagePath;

  /// Perbesar foto, 1.0–2.2.
  final double zoom;

  /// Posisi vertikal foto, 0 (atas) – 1 (bawah).
  final double posY;
  final CardText text;

  /// Samarkan baris nomor kartu dengan efek buram.
  final bool blur;

  /// Posisi atas samaran, 0.05–0.85 dari tinggi kartu.
  final double blurY;

  /// Saldo diganti titik di kartu ini.
  final bool hideBalance;

  static const minZoom = 1.0;
  static const maxZoom = 2.2;

  WalletCardLook copyWith({
    String? imagePath,
    bool clearImage = false,
    double? zoom,
    double? posY,
    CardText? text,
    bool? blur,
    double? blurY,
    bool? hideBalance,
  }) => WalletCardLook(
    imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    zoom: zoom ?? this.zoom,
    posY: posY ?? this.posY,
    text: text ?? this.text,
    blur: blur ?? this.blur,
    blurY: blurY ?? this.blurY,
    hideBalance: hideBalance ?? this.hideBalance,
  );

  static double _num(Object? v, double def, double lo, double hi) =>
      v is num ? v.toDouble().clamp(lo, hi) : def;

  factory WalletCardLook.fromJson(Map<String, dynamic> j) => WalletCardLook(
    imagePath: j['img'] is String && (j['img'] as String).isNotEmpty
        ? j['img'] as String
        : null,
    zoom: _num(j['zoom'], 1, minZoom, maxZoom),
    posY: _num(j['posY'], 0.5, 0, 1),
    text: CardText.values.asNameMap()[j['text']] ?? CardText.full,
    blur: j['blur'] == true,
    blurY: _num(j['blurY'], 0.52, 0.05, 0.85),
    hideBalance: j['hide'] == true,
  );

  Map<String, dynamic> toJson() => {
    if (imagePath != null) 'img': imagePath,
    'zoom': zoom,
    'posY': posY,
    'text': text.name,
    'blur': blur,
    'blurY': blurY,
    'hide': hideBalance,
  };

  @override
  bool operator ==(Object other) =>
      other is WalletCardLook &&
      other.imagePath == imagePath &&
      other.zoom == zoom &&
      other.posY == posY &&
      other.text == text &&
      other.blur == blur &&
      other.blurY == blurY &&
      other.hideBalance == hideBalance;

  @override
  int get hashCode =>
      Object.hash(imagePath, zoom, posY, text, blur, blurY, hideBalance);
}
