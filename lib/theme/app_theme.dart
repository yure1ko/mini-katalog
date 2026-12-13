import 'package:flutter/material.dart';

/// Bir tema (aydinlik veya karanlik) icin renk paleti.
class AppPalette {
  final Color bg;
  final Color surface;
  final Color ink;
  final Color accent;
  final Color gold;
  final Color muted;
  final Color line;

  const AppPalette({
    required this.bg,
    required this.surface,
    required this.ink,
    required this.accent,
    required this.gold,
    required this.muted,
    required this.line,
  });
}

class AppColors {
  static const light = AppPalette(
    bg: Color(0xFFFBF6F1),
    surface: Colors.white,
    ink: Color(0xFF2A1B1F),
    accent: Color(0xFF7A1F3D),
    gold: Color(0xFFB08D57),
    muted: Color(0xFF8A7A7E),
    line: Color(0xFFE9DDD6),
  );

  static const dark = AppPalette(
    bg: Color(0xFF171012),
    surface: Color(0xFF241A1E),
    ink: Color(0xFFF6ECE6),
    accent: Color(0xFFB23A63),
    gold: Color(0xFFD4B07A),
    muted: Color(0xFFB5A3A8),
    line: Color(0xFF3A2C31),
  );

  /// Aktif temaya gore paleti dondurur.
  static AppPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Uygulama genelindeki tema modu (aydinlik / karanlik).
/// Ana sayfadaki düğme bu degeri degistirir, MaterialApp dinler.
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);

/// Turkce buyuk harf donusumu (i -> İ, ı -> I).
String trUpper(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Baslik yazilari icin Lora (serif) fontu. Font dosyasi assets/fonts
/// klasorunde durur ve pubspec.yaml'da tanimlidir (ekstra paket gerekmez).
/// Renk verilmezse temadan (aydinlik/karanlik) otomatik gelir.
TextStyle serif(double size,
    {FontWeight weight = FontWeight.w600,
    Color? color,
    bool italic = false,
    double? letterSpacing}) {
  return TextStyle(
    fontFamily: 'Lora',
    fontSize: size,
    fontWeight: weight,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
    color: color,
    letterSpacing: letterSpacing,
  );
}

/// Kucuk, buyuk harfli etiket yazisi
TextStyle label(BuildContext context, {Color? color, double size = 10.5}) {
  return TextStyle(
    fontSize: size,
    letterSpacing: 1.6,
    fontWeight: FontWeight.w600,
    color: color ?? AppColors.of(context).muted,
  );
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: brightness,
    ).copyWith(
      primary: p.accent,
      onPrimary: Colors.white,
      surface: p.bg,
      onSurface: p.ink,
    ),
    scaffoldBackgroundColor: p.bg,
    iconTheme: IconThemeData(color: p.ink),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: brightness == Brightness.dark
          ? const Color(0xFF3A2C31)
          : const Color(0xFF2A1B1F),
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
