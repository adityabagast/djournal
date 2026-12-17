/// Tampilan kartu dompet (layar Dompet bergaya kartu).
///
/// Dua bagian:
/// - [WalletCover]: warna/gradien/motif dasar, disimpan di kolom
///   `wallets.color` sehingga ikut sinkron.
/// - [WalletCardLook]: foto kartu sendiri dan pengaturan privasi, disimpan
///   di pengaturan lokal `wallet_card.<id>`. Foto tidak pernah disinkronkan.
library;

enum CoverKind { color, gradient, pattern, template }

/// Kelompok desain di galeri Tampilan kartu.
enum CardDesignGroup { bank, ewallet, motif }

/// Bentuk hias template kartu (digambar di presentation).
enum TemplateMotif {
  arcs,
  waves,
  lines,
  slash,
  chevrons,
  hexagon,
  corner,
  diamonds,
  halfDisc,
  quarter,
  ring,
  ripples,
  signal,
}

/// Template kartu bank/e-wallet: warna khas merek, dan logo resmi kalau
/// berkasnya ada (`assets/brand/`). Logo adalah merek milik pemiliknya.
class CardTemplate {
  const CardTemplate(
    this.label,
    this.group,
    this.colors,
    this.motif, {
    this.chip = false,
    this.logo,
    this.wordmark,
    this.italic = false,
    this.spacing = 0,
  });

  /// Nama merek, sama di semua bahasa.
  final String label;
  final CardDesignGroup group;
  final List<int> colors;
  final TemplateMotif motif;

  /// Kartu fisik (bank dan e-money) digambar dengan chip.
  final bool chip;

  /// Aset logo; null = nama merek ditulis sebagai [wordmark].
  final String? logo;

  /// Tulisan nama di pojok logo untuk merek tanpa berkas logo. Gaya huruf
  /// buatan Nyawtat, bukan tiruan logo resmi.
  final String? wordmark;
  final bool italic;

  /// Jarak antar huruf [wordmark].
  final double spacing;

  /// Jenis kartu di pojok kanan bawah.
  String get kindLabel =>
      group == CardDesignGroup.bank ? 'DEBIT' : (chip ? 'E-MONEY' : 'E-WALLET');
}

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

  /// Desain kartu bawaan (digambar di presentation). Semua desain orisinal,
  /// tanpa logo atau gambar kartu bank sungguhan. Disimpan sebagai `pat:<nama>`;
  /// app versi lama yang belum mengenal nama baru memakai [defaultFor].
  static const patternPresets = <String, List<int>>{
    // Bank & debit (ada chip).
    'kartu': [0xFF0B2A5B, 0xFF1D4E89],
    'titan': [0xFF2B2F33, 0xFF50565C],
    'emas': [0xFF4A360B, 0xFF8A6A22],
    'hitam': [0xFF0B0B0C, 0xFF1A1B1D],
    'samudra': [0xFF0A3D62, 0xFF0C4F80],
    'zamrud': [0xFF0F4D3A, 0xFF16775A],
    // E-wallet & e-money.
    'segar': [0xFF0B6B3C, 0xFF0F8A4D],
    'violet': [0xFF3B1F73, 0xFF5E37A6],
    'langit': [0xFF0B4F93, 0xFF1670BF],
    'jingga': [0xFF8E340B, 0xFFB9531A],
    'marun': [0xFF5E1020, 0xFF932236],
    'holo': [0xFF3A2E6E, 0xFF2B6E7A, 0xFF6E2E5A],
    // Motif.
    'ombak': [0xFF0E4D6E, 0xFF16648A],
    'batik': [0xFF6E3418],
    'parang': [0xFF5B2A12, 0xFF8C5A26],
    'kawung': [0xFF1F2A44],
    'neon': [0xFF0D0F14],
    'senja': [0xFFE39A55, 0xFFC85E3C, 0xFF5A2F59],
  };

  /// Kelompok di galeri desain.
  static const designGroups = <CardDesignGroup, List<String>>{
    CardDesignGroup.bank: [
      'kartu',
      'titan',
      'emas',
      'hitam',
      'samudra',
      'zamrud',
    ],
    CardDesignGroup.ewallet: [
      'segar',
      'violet',
      'langit',
      'jingga',
      'marun',
      'holo',
    ],
    CardDesignGroup.motif: [
      'ombak',
      'batik',
      'parang',
      'kawung',
      'neon',
      'senja',
    ],
  };

  /// Template merek, disimpan sebagai `tpl:<nama>`; app versi lama yang belum
  /// mengenalnya memakai [defaultFor].
  static const templates = <String, CardTemplate>{
    'bca': CardTemplate(
      'BCA',
      CardDesignGroup.bank,
      [0xFF0B4C9B, 0xFF062E63],
      TemplateMotif.arcs,
      chip: true,
      logo: 'assets/brand/bca.png',
    ),
    'mandiri': CardTemplate(
      'Mandiri',
      CardDesignGroup.bank,
      [0xFF0A2A5E, 0xFF123F7A],
      TemplateMotif.waves,
      chip: true,
      wordmark: 'mandiri',
    ),
    'bri': CardTemplate(
      'BRI',
      CardDesignGroup.bank,
      [0xFF0A5AA8, 0xFF04376B],
      TemplateMotif.lines,
      chip: true,
      wordmark: 'BRI',
      spacing: 1,
    ),
    'bni': CardTemplate(
      'BNI',
      CardDesignGroup.bank,
      [0xFFA84E14, 0xFF0E5F66],
      TemplateMotif.slash,
      chip: true,
      wordmark: 'BNI',
      italic: true,
    ),
    'btn': CardTemplate(
      'BTN',
      CardDesignGroup.bank,
      [0xFF14508A, 0xFF0A2F55],
      TemplateMotif.chevrons,
      chip: true,
      wordmark: 'BTN',
      spacing: 1,
    ),
    'bsi': CardTemplate(
      'BSI',
      CardDesignGroup.bank,
      [0xFF0F7266, 0xFF07463E],
      TemplateMotif.hexagon,
      chip: true,
      wordmark: 'BSI',
      spacing: 2,
    ),
    'cimb': CardTemplate(
      'CIMB Niaga',
      CardDesignGroup.bank,
      [0xFF8E1426, 0xFF560B16],
      TemplateMotif.corner,
      chip: true,
      wordmark: 'CIMB NIAGA',
    ),
    'permata': CardTemplate(
      'Permata',
      CardDesignGroup.bank,
      [0xFF1C6E4A, 0xFF0E3F2B],
      TemplateMotif.diamonds,
      chip: true,
      wordmark: 'PermataBank',
    ),
    'jago': CardTemplate(
      'Jago',
      CardDesignGroup.bank,
      [0xFF9A5C08, 0xFF6B3F03],
      TemplateMotif.halfDisc,
      chip: true,
      wordmark: 'jago',
    ),
    'blu': CardTemplate(
      'blu',
      CardDesignGroup.bank,
      [0xFF0C7694, 0xFF084F63],
      TemplateMotif.quarter,
      chip: true,
      wordmark: 'blu',
      italic: true,
    ),
    'seabank': CardTemplate(
      'SeaBank',
      CardDesignGroup.bank,
      [0xFFB24C12, 0xFF7E3108],
      TemplateMotif.ripples,
      chip: true,
      wordmark: 'SeaBank',
    ),
    'jenius': CardTemplate(
      'Jenius',
      CardDesignGroup.bank,
      [0xFF0B6E8E, 0xFF06485E],
      TemplateMotif.ring,
      chip: true,
      wordmark: 'jenius',
      spacing: 1,
    ),
    'gopay': CardTemplate(
      'GoPay',
      CardDesignGroup.ewallet,
      [0xFF0B7A3E, 0xFF065227],
      TemplateMotif.quarter,
      logo: 'assets/brand/gopay.svg',
    ),
    'ovo': CardTemplate(
      'OVO',
      CardDesignGroup.ewallet,
      [0xFF4C2A86, 0xFF2E1856],
      TemplateMotif.ring,
      wordmark: 'OVO',
      spacing: 3,
    ),
    'dana': CardTemplate(
      'DANA',
      CardDesignGroup.ewallet,
      [0xFF0F6FC0, 0xFF084A85],
      TemplateMotif.ripples,
      wordmark: 'DANA',
      spacing: 1,
    ),
    'shopeepay': CardTemplate(
      'ShopeePay',
      CardDesignGroup.ewallet,
      [0xFFB8431A, 0xFF7E2A0B],
      TemplateMotif.slash,
      logo: 'assets/brand/shopeepay.png',
    ),
    'linkaja': CardTemplate(
      'LinkAja',
      CardDesignGroup.ewallet,
      [0xFFA11B23, 0xFF6B0E14],
      TemplateMotif.chevrons,
      wordmark: 'LinkAja!',
      italic: true,
    ),
    'flazz': CardTemplate(
      'Flazz',
      CardDesignGroup.ewallet,
      [0xFF1B5FAE, 0xFF0C3263],
      TemplateMotif.lines,
      chip: true,
      wordmark: 'Flazz',
      italic: true,
    ),
    'emoney': CardTemplate(
      'e-money',
      CardDesignGroup.ewallet,
      [0xFF30415F, 0xFF172236],
      TemplateMotif.arcs,
      chip: true,
      wordmark: 'e-money',
    ),
    'tapcash': CardTemplate(
      'TapCash',
      CardDesignGroup.ewallet,
      [0xFF0E5F66, 0xFF07383D],
      TemplateMotif.signal,
      chip: true,
      wordmark: 'TapCash',
    ),
    'brizzi': CardTemplate(
      'Brizzi',
      CardDesignGroup.ewallet,
      [0xFF0A5AA8, 0xFF04376B],
      TemplateMotif.corner,
      chip: true,
      wordmark: 'BRIZZI',
      italic: true,
      spacing: 1,
    ),
  };

  /// Kata (atau dua kata bersebelahan) di nama dompet → template. Kartu
  /// e-money didahulukan: "Flazz BCA" → Flazz.
  static const _templateWords = <String, String>{
    'flazz': 'flazz',
    'emoney': 'emoney',
    'tapcash': 'tapcash',
    'brizzi': 'brizzi',
    'bca': 'bca',
    'mybca': 'bca',
    'mandiri': 'mandiri',
    'livin': 'mandiri',
    'bri': 'bri',
    'brimo': 'bri',
    'bni': 'bni',
    'btn': 'btn',
    'bsi': 'bsi',
    'cimb': 'cimb',
    'permata': 'permata',
    'jago': 'jago',
    'blu': 'blu',
    'seabank': 'seabank',
    'jenius': 'jenius',
    'gopay': 'gopay',
    'ovo': 'ovo',
    'dana': 'dana',
    'shopeepay': 'shopeepay',
    'shopee': 'shopeepay',
    'linkaja': 'linkaja',
  };

  /// Template yang cocok dengan nama dompet, atau null.
  static String? templateFor(String name, String walletType) {
    final words = name
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final found = {
      ...words,
      for (var i = 1; i < words.length; i++) words[i - 1] + words[i],
    };
    for (final e in _templateWords.entries) {
      // "dana" juga kata biasa ("Dana darurat").
      if (e.key == 'dana' && walletType != 'ewallet') continue;
      if (found.contains(e.key)) return e.value;
    }
    return null;
  }

  static WalletCover template(String key) =>
      WalletCover._(CoverKind.template, key, templates[key]!.colors);

  /// Desain bergaya kartu bank: digambar dengan chip dan simbol nirkontak.
  static bool hasChip(String key) =>
      designGroups[CardDesignGroup.bank]!.contains(key);

  /// Kata di nama dompet → desain yang warnanya mirip. Hanya kecocokan warna;
  /// tidak ada logo atau gambar kartu bank yang ditiru.
  static const _suggestByName = <String, List<String>>{
    'bca': ['kartu', 'langit', 'titan'],
    'mandiri': ['kartu', 'emas', 'titan'],
    'bri': ['langit', 'kartu', 'samudra'],
    'brimo': ['langit', 'kartu', 'samudra'],
    'bni': ['jingga', 'zamrud', 'kartu'],
    'btn': ['kartu', 'jingga', 'titan'],
    'bsi': ['zamrud', 'segar', 'emas'],
    'cimb': ['marun', 'hitam', 'titan'],
    'blu': ['samudra', 'langit', 'kartu'],
    'jago': ['jingga', 'emas', 'hitam'],
    'seabank': ['jingga', 'langit', 'kartu'],
    'jenius': ['langit', 'samudra', 'hitam'],
    'gopay': ['segar', 'zamrud', 'samudra'],
    'ovo': ['violet', 'holo', 'kartu'],
    'dana': ['langit', 'samudra', 'kartu'],
    'shopeepay': ['jingga', 'marun', 'emas'],
    'shopee': ['jingga', 'marun', 'emas'],
    'linkaja': ['marun', 'jingga', 'hitam'],
    'flazz': ['kartu', 'langit', 'holo'],
    'tunai': ['zamrud', 'emas', 'batik'],
    'cash': ['zamrud', 'emas', 'batik'],
  };

  /// Tiga desain yang disarankan untuk dompet bernama [name].
  static List<String> suggestFor(String name, String walletType) {
    final words = name.toLowerCase().split(RegExp(r'[^a-z0-9]+'));
    for (final w in words) {
      if (_suggestByName[w] case final s?) return s;
    }
    final joined = words.join();
    for (final e in _suggestByName.entries) {
      if (e.key.length >= 5 && joined.contains(e.key)) return e.value;
    }
    return switch (walletType) {
      'bank' => const ['kartu', 'titan', 'hitam'],
      'ewallet' => const ['segar', 'violet', 'langit'],
      'cash' => const ['zamrud', 'emas', 'batik'],
      _ => const ['hitam', 'holo', 'neon'],
    };
  }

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

  /// Baca nilai `wallets.color`: `#RRGGBB`, `grad:<nama>`, `pat:<nama>`, atau
  /// `tpl:<nama>`. Nilai kosong/tidak dikenal memakai [defaultFor].
  static WalletCover parse(String? raw, String walletType) {
    final v = raw?.trim() ?? '';
    if (v.startsWith('tpl:') && templates.containsKey(v.substring(4))) {
      return template(v.substring(4));
    }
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
    CoverKind.template => 'tpl:$key',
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
