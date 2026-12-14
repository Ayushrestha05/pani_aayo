import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'semantic_colors.dart';

abstract final class AppTheme {
  static const seed = Color(0xFF0B6E99);

  static ColorScheme fallbackLight() =>
      ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light);
  static ColorScheme fallbackDark() =>
      ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark);

  static ThemeData build(ColorScheme scheme) {
    // Trigger font loading; family names are used via TextTheme.apply.
    // (google_fonts text-theme helpers target flutter/material types.)
    final jakartaFamily = GoogleFonts.plusJakartaSans().fontFamily;
    final devanagariFamily = GoogleFonts.notoSansDevanagari().fontFamily;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: [PaniSemanticColors.fromScheme(scheme)],
    );
    final textTheme = base.textTheme.apply(
      fontFamily: jakartaFamily,
      fontFamilyFallback: [devanagariFamily ?? 'Noto Sans Devanagari'],
    );
    return base.copyWith(
      textTheme: textTheme,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    );
  }
}
