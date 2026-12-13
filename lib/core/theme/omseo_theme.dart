import 'package:flutter/material.dart';
import 'omseo_colors.dart';

/// Typography styles distinguishing readable diary sans-serif from dignified
/// serif scripture passages using bundled Pretendard & Noto Serif KR fonts.
abstract final class OmseoTypography {
  static const String sansFamily = 'Pretendard';
  static const String serifFamily = 'NotoSerifKR';

  static const List<String> sansFallback = [
    'Apple SD Gothic Neo',
    'sans-serif',
  ];

  static const List<String> serifFallback = [
    'Georgia',
    'AppleMyungjo',
    'serif',
  ];

  static TextStyle scriptureVerse(BuildContext context, {double fontSize = 18}) {
    final palette = context.omseoColors;
    return TextStyle(
      fontFamily: serifFamily,
      fontFamilyFallback: serifFallback,
      fontSize: fontSize,
      height: 1.88,
      letterSpacing: 0.1,
      fontWeight: FontWeight.w400,
      color: palette.textPrimary,
    );
  }

  static TextStyle scriptureSource(BuildContext context) {
    final palette = context.omseoColors;
    return TextStyle(
      fontFamily: serifFamily,
      fontFamilyFallback: serifFallback,
      fontSize: 13,
      height: 1.5,
      letterSpacing: 0.25,
      fontWeight: FontWeight.w600,
      color: palette.accent,
    );
  }

  static TextStyle diaryBody(BuildContext context, {double fontSize = 15.5}) {
    final palette = context.omseoColors;
    return TextStyle(
      fontFamily: sansFamily,
      fontFamilyFallback: sansFallback,
      fontSize: fontSize,
      height: 1.75,
      color: palette.textPrimary,
    );
  }

  static TextStyle reflectionBody(BuildContext context) {
    final palette = context.omseoColors;
    return TextStyle(
      fontFamily: sansFamily,
      fontFamilyFallback: sansFallback,
      fontSize: 14.8,
      height: 1.76,
      color: palette.textPrimary.withValues(alpha: 0.9),
    );
  }
}

/// Application Material 3 themes for Hanji (Light) and Temple Night (Dark).
abstract final class OmseoTheme {
  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        palette: OmseoPalette.hanji,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        palette: OmseoPalette.templeNight,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required OmseoPalette palette,
  }) {
    final isLight = brightness == Brightness.light;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: isLight ? const Color(0xFFFDFBF7) : const Color(0xFF141413),
      secondary: palette.inkWash,
      onSecondary: palette.background,
      error: isLight ? const Color(0xFFA64B42) : const Color(0xFFD9847B),
      onError: const Color(0xFFFFFFFF),
      surface: palette.surface,
      onSurface: palette.textPrimary,
      onSurfaceVariant: palette.textSecondary,
      outline: palette.divider,
      outlineVariant: palette.divider,
      surfaceContainerLowest: palette.background,
      surfaceContainerLow: palette.surface,
      surfaceContainer: palette.surfaceElevated,
      surfaceContainerHigh: palette.surfaceElevated,
      surfaceContainerHighest: palette.accentSoft,
    );

    final baseTextTheme =
        (isLight ? Typography.blackMountainView : Typography.whiteMountainView)
            .apply(
      bodyColor: palette.textPrimary,
      displayColor: palette.textPrimary,
      fontFamily: OmseoTypography.sansFamily,
      fontFamilyFallback: OmseoTypography.sansFallback,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: OmseoTypography.sansFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      dividerColor: palette.divider,
      textTheme: baseTextTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: OmseoTypography.serifFamily,
          fontFamilyFallback: OmseoTypography.serifFallback,
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: palette.textPrimary,
          letterSpacing: 0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surfaceElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.divider, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.surface,
        selectedColor: palette.accentSoft,
        side: BorderSide(color: palette.divider),
        labelStyle: TextStyle(
          fontSize: 13.5,
          color: palette.textPrimary,
          fontFamilyFallback: OmseoTypography.sansFallback,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceElevated,
        hintStyle: TextStyle(color: palette.textSecondary.withValues(alpha: 0.7)),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.accent, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor:
              isLight ? const Color(0xFFFDFBF7) : const Color(0xFF141413),
          minimumSize: const Size(0, 50),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.divider),
          minimumSize: const Size(0, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: palette.accentSoft,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? palette.accent : palette.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? palette.accent : palette.textSecondary,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: palette.divider,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
