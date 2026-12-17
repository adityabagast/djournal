import 'package:flutter/material.dart';

import 'tokens.dart';

/// Warna merek yang sama di mode terang dan gelap: kartu Total saldo,
/// layar kunci, dan splash. Sekaligus warna aksen bawaan ("Hijau sage").
abstract final class AppColors {
  static const hero = Color(0xFF1F5F4E);
  static const onHero = Color(0xFFFFFFFF);
  static const onHeroMuted = Color(0xFFD3E6DE);
}

/// Satu pilihan warna aksen. [id] yang disimpan di app_settings
/// ('accent_color'); [color] adalah warna dasar, warna turunannya dihitung
/// di [AppPalette.withAccent].
class AccentOption {
  const AccentOption(this.id, this.color);

  final String id;
  final Color color;
}

/// Pilihan warna aksen di Pengaturan › Tampilan.
abstract final class AccentPresets {
  static const sage = AccentOption('sage', AppColors.hero);
  static const ocean = AccentOption('ocean', Color(0xFF1D4E89));
  static const violet = AccentOption('violet', Color(0xFF5B3E9B));
  static const rose = AccentOption('rose', Color(0xFFA83B62));
  static const pink = AccentOption('pink', Color(0xFFD8467E));
  static const amber = AccentOption('amber', Color(0xFF8A5A12));
  static const teal = AccentOption('teal', Color(0xFF116B72));

  static const all = [sage, ocean, violet, rose, pink, amber, teal];

  /// Jumlah warna kustom yang diingat di 'accent_recent'.
  static const maxRecent = 6;

  /// '#RRGGBB' (tanda # opsional, huruf besar/kecil bebas).
  static bool isHex(String s) =>
      RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(s.trim());

  /// '1f5f4e' / '#1f5f4e' → '#1F5F4E'. Panggil hanya bila [isHex].
  static String normalizeHex(String s) =>
      '#${s.trim().replaceFirst('#', '').toUpperCase()}';

  /// Nilai 'accent_recent' (hex dipisah koma, terbaru dulu) → daftar hex.
  /// Entri rusak dibuang.
  static List<String> parseRecent(String? raw) => [
    for (final s in (raw ?? '').split(','))
      if (isHex(s)) normalizeHex(s),
  ].take(maxRecent).toList();

  /// [hex] dipindah ke depan [recent], tanpa duplikat, maksimal [maxRecent].
  static List<String> addRecent(List<String> recent, String hex) {
    final h = normalizeHex(hex);
    return [h, ...recent.where((x) => x != h)].take(maxRecent).toList();
  }

  /// Nilai 'accent_color' di app_settings → warna dasar. Belum dipilih
  /// atau tidak dikenal jatuh ke [sage]; string '#RRGGBB' dibaca sebagai
  /// warna kustom (untuk color picker nanti).
  static Color resolve(String? id) {
    if (id != null && id.startsWith('#')) {
      try {
        return hexColor(id);
      } on FormatException {
        // Nilai rusak: pakai bawaan di bawah.
      }
    }
    for (final o in all) {
      if (o.id == id) return o.color;
    }
    return sage.color;
  }
}

/// Token warna yang ikut tema (canvas: baris "Mode gelap").
/// Ambil lewat `context.colors`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.hero,
    required this.onHero,
    required this.onHeroMuted,
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.faint,
    required this.line,
    required this.divider,
    required this.track,
    required this.handle,
    required this.subtle,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.expense,
    required this.income,
    required this.warning,
    required this.warnSoft,
    required this.onWarnSoft,
    required this.highlight,
    required this.shadow,
    required this.dangerSoft,
    required this.onDangerSoft,
    required this.flame,
    required this.flameSoft,
    required this.mint,
    required this.blue,
    required this.gold,
    required this.heat,
    required this.heatLow,
    required this.shelf,
    required this.bookCover,
    required this.bookInk,
  });

  final bool isDark;

  /// Warna merek: kartu Total saldo, layar kunci, splash. Bisa diganti di
  /// Pengaturan › Tampilan › Warna aksen, sama di mode terang dan gelap.
  final Color hero;
  final Color onHero;
  final Color onHeroMuted;
  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;

  /// Abu-abu paling pucat: ikon seret, panah kecil.
  final Color faint;
  final Color line;
  final Color divider;
  final Color track;

  /// Pegangan bottom sheet dan garis putus-putus.
  final Color handle;

  /// Latar kotak info yang sedikit beda dari halaman.
  final Color subtle;

  /// Aksen: tombol utama, ikon aktif, bar progres.
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color onPrimarySoft;
  final Color expense;
  final Color income;
  final Color warning;
  final Color warnSoft;
  final Color onWarnSoft;

  /// Sorotan kata yang cocok di pencarian.
  final Color highlight;
  final Color shadow;

  /// Lencana "Besok"/sisa budget menipis.
  final Color dangerSoft;
  final Color onDangerSoft;

  /// Api streak.
  final Color flame;
  final Color flameSoft;

  /// Latar layar kunci dan splash.
  final Color mint;

  /// Warna data kedua (grafik, aset).
  final Color blue;

  /// Emas: data aset dan lencana.
  final Color gold;

  /// Peta hari tercatat: penuh (uang + jurnal) dan sebagian.
  final Color heat;
  final Color heatLow;

  /// Rak buku jurnal: papan, sampul buku bawaan, tulisan di sampul.
  final Color shelf;
  final Color bookCover;
  final Color bookInk;

  static const light = AppPalette(
    isDark: false,
    hero: AppColors.hero,
    onHero: AppColors.onHero,
    onHeroMuted: AppColors.onHeroMuted,
    background: Color(0xFFF6F5F1),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1B1F1D),
    muted: Color(0xFF5C625F),
    faint: Color(0xFF8A8F8C),
    line: Color(0xFFE9E6DF),
    divider: Color(0xFFF1EFEA),
    track: Color(0xFFECEAE4),
    handle: Color(0xFFD9D6CD),
    subtle: Color(0xFFFAF9F6),
    primary: Color(0xFF1F5F4E),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFDBE5E3),
    onPrimarySoft: Color(0xFF1F5F4E),
    expense: Color(0xFFA3401C),
    income: Color(0xFF17624A),
    warning: Color(0xFF9A5B12),
    warnSoft: Color(0xFFFBF3D6),
    onWarnSoft: Color(0xFF5B4A12),
    highlight: Color(0xFFFDE9A8),
    shadow: Color(0xFF1B1F1D),
    dangerSoft: Color(0xFFFBE4DC),
    onDangerSoft: Color(0xFF7A2A10),
    flame: Color(0xFFC2410C),
    flameSoft: Color(0xFFFFEDE1),
    mint: Color(0xFFCDEBDD),
    blue: Color(0xFF1D4E89),
    gold: Color(0xFFD4A017),
    heat: Color(0xFF8DBBA7),
    heatLow: Color(0xFFDBE5E3),
    shelf: Color(0xFFDDD3BE),
    bookCover: Color(0xFFC9B79A),
    bookInk: Color(0xFF3A2F1E),
  );

  static const dark = AppPalette(
    isDark: true,
    hero: AppColors.hero,
    onHero: AppColors.onHero,
    onHeroMuted: AppColors.onHeroMuted,
    background: Color(0xFF111513),
    surface: Color(0xFF1A1F1D),
    ink: Color(0xFFE6EBE8),
    muted: Color(0xFFA0A8A4),
    faint: Color(0xFF848C88),
    line: Color(0xFF2A302D),
    divider: Color(0xFF222826),
    track: Color(0xFF2B322F),
    handle: Color(0xFF3A423E),
    subtle: Color(0xFF161A18),
    primary: Color(0xFF84A79E),
    onPrimary: Color(0xFF0C241E),
    primarySoft: Color(0xFF1C332D),
    onPrimarySoft: Color(0xFFA5BFB8),
    expense: Color(0xFFF2A285),
    income: Color(0xFF7DD3AE),
    warning: Color(0xFFE8B46A),
    warnSoft: Color(0xFF3A3019),
    onWarnSoft: Color(0xFFE8D29A),
    highlight: Color(0xFF5A4A16),
    shadow: Color(0xFF000000),
    dangerSoft: Color(0xFF3D211A),
    onDangerSoft: Color(0xFFF6BFA9),
    flame: Color(0xFFFB923C),
    flameSoft: Color(0xFF3A2416),
    mint: Color(0xFF111513),
    blue: Color(0xFF9DC0EA),
    gold: Color(0xFFE8C25A),
    heat: Color(0xFF3F7A66),
    heatLow: Color(0xFF2E4F44),
    shelf: Color(0xFF3A3326),
    bookCover: Color(0xFFB09C7C),
    bookInk: Color(0xFF2A2014),
  );

  /// Warna teks/ikon kategori. Di mode gelap dinaikkan terangnya supaya
  /// terbaca di atas latar gelap.
  Color fg(Color c) {
    if (!isDark) return c;
    final hsl = HSLColor.fromColor(c);
    return hsl.lightness >= 0.72 ? c : hsl.withLightness(0.74).toColor();
  }

  /// Latar lembut untuk chip kategori, diturunkan dari warna utamanya.
  Color soft(Color c) => isDark
      ? Color.lerp(c, surface, 0.78)!
      : Color.lerp(c, Colors.white, 0.86)!;

  /// Lingkaran pastel di belakang maskot; di mode gelap jadi versi redupnya.
  Color tint(Color pastel) {
    if (!isDark) return pastel;
    final hsl = HSLColor.fromColor(pastel);
    return hsl
        .withSaturation(hsl.saturation.clamp(0, 0.24))
        .withLightness(0.17)
        .toColor();
  }

  /// Segmen terpilih di atas track: putih di mode terang, sedikit lebih
  /// terang dari track di mode gelap.
  Color get raised => isDark ? handle : surface;

  /// Hanya token aksen (hero + primary) yang bisa ditimpa; sisanya ikut
  /// palet dasar. Dipakai [withAccent].
  @override
  AppPalette copyWith({
    Color? hero,
    Color? onHero,
    Color? onHeroMuted,
    Color? primary,
    Color? onPrimary,
    Color? primarySoft,
    Color? onPrimarySoft,
  }) => AppPalette(
    isDark: isDark,
    hero: hero ?? this.hero,
    onHero: onHero ?? this.onHero,
    onHeroMuted: onHeroMuted ?? this.onHeroMuted,
    background: background,
    surface: surface,
    ink: ink,
    muted: muted,
    faint: faint,
    line: line,
    divider: divider,
    track: track,
    handle: handle,
    subtle: subtle,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primarySoft: primarySoft ?? this.primarySoft,
    onPrimarySoft: onPrimarySoft ?? this.onPrimarySoft,
    expense: expense,
    income: income,
    warning: warning,
    warnSoft: warnSoft,
    onWarnSoft: onWarnSoft,
    highlight: highlight,
    shadow: shadow,
    dangerSoft: dangerSoft,
    onDangerSoft: onDangerSoft,
    flame: flame,
    flameSoft: flameSoft,
    mint: mint,
    blue: blue,
    gold: gold,
    heat: heat,
    heatLow: heatLow,
    shelf: shelf,
    bookCover: bookCover,
    bookInk: bookInk,
  );

  /// Palet dengan warna aksen [seed] menggantikan hijau bawaan: token hero
  /// dan primary berubah, warna semantic (expense/income/warning) dan
  /// netral tetap. Warna turunan dihitung dari hue [seed] supaya mode
  /// terang dan gelap tetap satu keluarga warna.
  AppPalette withAccent(Color seed) {
    if (seed == AppColors.hero) return this;
    final hsl = HSLColor.fromColor(seed);
    final onHero = readableOn(seed);
    final onHeroMuted = Color.lerp(onHero, seed, 0.2)!;
    if (!isDark) {
      // Terang: primary gelap sedikit supaya teks putih tetap terbaca.
      final primary = hsl
          .withLightness(hsl.lightness.clamp(0.22, 0.52).toDouble())
          .toColor();
      final primarySoft = Color.lerp(primary, Colors.white, 0.86)!;
      return copyWith(
        hero: seed,
        onHero: onHero,
        onHeroMuted: onHeroMuted,
        primary: primary,
        onPrimary: readableOn(primary),
        primarySoft: primarySoft,
        // Warna kustom yang terang digelapkan supaya tetap terbaca.
        onPrimarySoft: contrastRatio(seed, primarySoft) >= 4.5
            ? seed
            : _withContrast(primary, primarySoft),
      );
    }
    // Gelap: primary dinaikkan terangnya dan dijenuhkan sedang, seperti
    // pasangan hijau tua ↔ hijau muda di palet bawaan.
    final saturation = hsl.saturation.clamp(0.30, 0.52).toDouble();
    final primary = hsl.withLightness(0.64).withSaturation(saturation);
    final primarySoft = Color.lerp(primary.toColor(), surface, 0.78)!;
    return copyWith(
      hero: seed,
      onHero: onHero,
      onHeroMuted: onHeroMuted,
      primary: primary.toColor(),
      onPrimary: hsl.withLightness(0.13).toColor(),
      primarySoft: primarySoft,
      onPrimarySoft: _withContrast(
        primary.withLightness(0.76).toColor(),
        primarySoft,
        lighter: true,
      ),
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension AppPaletteContext on BuildContext {
  /// Tanpa [buildTheme] (mis. MaterialApp polos di tes) jatuh ke palet
  /// sesuai kecerahan tema.
  AppPalette get colors {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }
}

Color hexColor(String hex) =>
    Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));

/// Rasio kontras WCAG antara dua warna (1–21).
double contrastRatio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

/// [c] digelapkan (atau diterangkan bila [lighter]) bertahap sampai
/// kontrasnya dengan [bg] minimal [min].
Color _withContrast(
  Color c,
  Color bg, {
  double min = 4.5,
  bool lighter = false,
}) {
  var hsl = HSLColor.fromColor(c);
  while (contrastRatio(hsl.toColor(), bg) < min) {
    final l = hsl.lightness + (lighter ? 0.02 : -0.02);
    if (l < 0 || l > 1) break;
    hsl = hsl.withLightness(l);
  }
  return hsl.toColor();
}

/// Kebalikan [hexColor]: warna → '#RRGGBB' (alpha diabaikan).
String colorHex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Teks/ikon yang paling terbaca di atas [bg]: putih atau tinta gelap,
/// dipilih berdasarkan rasio kontras WCAG (minimal ~4:1).
Color readableOn(Color bg) {
  const ink = Color(0xFF1B1F1D);
  const white = Color(0xFFFFFFFF);
  final lum = bg.computeLuminance();
  double contrast(Color c) {
    final cl = c.computeLuminance();
    final hi = cl > lum ? cl : lum;
    final lo = cl > lum ? lum : cl;
    return (hi + 0.05) / (lo + 0.05);
  }

  return contrast(white) >= contrast(ink) ? white : ink;
}

/// Gaya teks tombol berbasis tema. `textStyle` di ButtonStyle MENGGANTIKAN
/// gaya tema (tidak digabung), jadi tanpa ini label tombol kehilangan Poppins.
TextStyle buttonTextStyle(BuildContext context, TextStyle overrides) =>
    Theme.of(context).textTheme.labelLarge!.merge(overrides);

/// Membangun tema untuk [brightness] dengan warna aksen [accent]
/// (bawaan: hijau sage [AppColors.hero]).
ThemeData buildTheme(Brightness brightness, {Color accent = AppColors.hero}) {
  final c = (brightness == Brightness.dark ? AppPalette.dark : AppPalette.light)
      .withAccent(accent);
  final scheme = ColorScheme.fromSeed(seedColor: c.hero, brightness: brightness)
      .copyWith(
        primary: c.primary,
        onPrimary: c.onPrimary,
        primaryContainer: c.primarySoft,
        onPrimaryContainer: c.onPrimarySoft,
        secondaryContainer: c.primarySoft,
        onSecondaryContainer: c.onPrimarySoft,
        surface: c.background,
        onSurface: c.ink,
        onSurfaceVariant: c.muted,
        surfaceContainerLowest: c.surface,
        surfaceContainerLow: c.surface,
        surfaceContainer: c.surface,
        surfaceContainerHigh: c.surface,
        surfaceContainerHighest: c.track,
        outline: c.line,
        outlineVariant: c.divider,
        error: c.expense,
      );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    // Didaftarkan di pubspec.yaml (flutter > fonts) dengan 4 ketebalan.
    fontFamily: 'Poppins',
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadePageTransitionsBuilder(),
        TargetPlatform.windows: FadePageTransitionsBuilder(),
        TargetPlatform.linux: FadePageTransitionsBuilder(),
      },
    ),
    extensions: [c],
  );
  final text = base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink);
  // Isian bergaya lembut: latar sedikit lebih gelap, tanpa garis tepi.
  const inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
    borderSide: BorderSide.none,
  );
  return base.copyWith(
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.ink,
      elevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(
        fontSize: AppFontSize.heading,
        fontWeight: FontWeight.w600,
        color: c.ink,
      ),
    ),
    // Tombol kembali dan tutup berbentuk lingkaran (desain 2027).
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const RoundGlyph(Icons.arrow_back_rounded),
      closeButtonIconBuilder: (_) => const RoundGlyph(Icons.close_rounded),
    ),
    dividerTheme: DividerThemeData(color: c.divider),
    dialogTheme: DialogThemeData(backgroundColor: c.surface),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.subtle,
      border: inputBorder,
      enabledBorder: inputBorder,
      disabledBorder: inputBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        borderSide: BorderSide(color: c.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        borderSide: BorderSide(color: c.expense),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.lg,
      ),
    ),
    // Tombol berbentuk kapsul.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        minimumSize: const Size(0, 44),
        shape: const StadiumBorder(),
        textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        shape: const StadiumBorder(),
        side: BorderSide(color: c.line),
        textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: c.line),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onPrimary : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary : null,
      ),
    ),
  );
}

/// Bayangan halus kartu di mode terang; mode gelap memakai garis tipis
/// karena bayangan tidak terlihat di latar gelap.
List<BoxShadow>? cardShadow(AppPalette c) => c.isDark
    ? null
    : const [
        BoxShadow(
          color: Color(0x0A1B1F1D),
          blurRadius: 2,
          offset: Offset(0, 1),
        ),
        BoxShadow(
          color: Color(0x0F1B1F1D),
          blurRadius: 20,
          offset: Offset(0, 6),
        ),
      ];

/// Bayangan kecil: segmen terpilih, tombol PIN.
List<BoxShadow> controlShadow(AppPalette c) => [
  BoxShadow(
    color: c.shadow.withValues(alpha: c.isDark ? 0.4 : 0.1),
    blurRadius: 3,
    offset: const Offset(0, 1),
  ),
];

/// Elemen yang mengapung di atas isi: dock.
List<BoxShadow> floatingShadow(AppPalette c) => [
  BoxShadow(
    color: c.shadow.withValues(alpha: c.isDark ? 0.45 : 0.1),
    blurRadius: 32,
    offset: const Offset(0, 12),
  ),
];

/// Panel yang menempel di bawah layar: keypad, sheet aktivitas dompet.
List<BoxShadow> bottomPanelShadow(AppPalette c) => [
  BoxShadow(
    color: c.shadow.withValues(alpha: c.isDark ? 0.45 : 0.1),
    blurRadius: 30,
    offset: const Offset(0, -10),
  ),
];

/// Kartu dompet besar. Warnanya sama di mode terang dan gelap.
const walletShadow = [
  BoxShadow(
    color: Color(0x38000000),
    blurRadius: 32,
    offset: Offset(0, 14),
  ),
];

/// Kartu dompet kecil di Keuangan.
const walletSmallShadow = [
  BoxShadow(color: Color(0x29000000), blurRadius: 20, offset: Offset(0, 8)),
];

/// Garis tepi tipis pengganti bayangan di mode gelap.
BorderSide edgeSide(AppPalette c) => c.isDark
    ? BorderSide(color: Colors.white.withValues(alpha: 0.05))
    : BorderSide.none;

/// Segmen di dalam track berbentuk kapsul.
BoxDecoration segmentDecoration(AppPalette c, {required bool selected}) =>
    BoxDecoration(
      color: selected ? c.raised : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      boxShadow: selected ? controlShadow(c) : null,
    );

/// Pindah layar: halaman baru muncul dengan fade singkat.
class FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadePageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.short;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: AppMotion.curve)),
    child: child,
  );
}

/// Kartu tanpa garis tepi dengan bayangan halus, dipakai di hampir semua
/// layar.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  static const radius = AppRadius.xl;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: cardShadow(c),
      ),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: edgeSide(c),
        ),
        child: Container(
          width: double.infinity,
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Ikon di dalam lingkaran bergaris tipis: tombol kembali/tutup di AppBar.
class RoundGlyph extends StatelessWidget {
  const RoundGlyph(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: c.surface,
        shape: BoxShape.circle,
        border: Border.all(color: c.line),
      ),
      child: Icon(icon, size: 20, color: c.ink),
    );
  }
}
