import 'package:flutter/material.dart';

/// OMSEO brand color palette supporting Hanji (Light) and Temple Night (Dark).
@immutable
class OmseoPalette extends ThemeExtension<OmseoPalette> {
  const OmseoPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.accent,
    required this.accentSoft,
    required this.beadEmpty,
    required this.inkWash,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
  final Color accent;
  final Color accentSoft;
  final Color beadEmpty;
  final Color inkWash;

  /// Warm Korean Hanji paper palette (Light mode).
  static const hanji = OmseoPalette(
    background: Color(0xFFF6F3EC),
    surface: Color(0xFFEFECE2),
    surfaceElevated: Color(0xFFFAF8F2),
    textPrimary: Color(0xFF1F1E1C),
    textSecondary: Color(0xFF5C5850),
    divider: Color(0xFFDED8CA),
    accent: Color(0xFF9A7B4F),
    accentSoft: Color(0xFFE8DFCD),
    beadEmpty: Color(0xFFD5CEBE),
    inkWash: Color(0xFF3A3732),
  );

  /// Deep temple night ink palette (Dark mode).
  static const templeNight = OmseoPalette(
    background: Color(0xFF141413),
    surface: Color(0xFF1E1D1B),
    surfaceElevated: Color(0xFF262421),
    textPrimary: Color(0xFFE8E3D9),
    textSecondary: Color(0xFF9E988E),
    divider: Color(0xFF2C2A27),
    accent: Color(0xFFC8A96E),
    accentSoft: Color(0xFF332D22),
    beadEmpty: Color(0xFF393631),
    inkWash: Color(0xFFD0C9BC),
  );

  @override
  OmseoPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? divider,
    Color? accent,
    Color? accentSoft,
    Color? beadEmpty,
    Color? inkWash,
  }) {
    return OmseoPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      divider: divider ?? this.divider,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      beadEmpty: beadEmpty ?? this.beadEmpty,
      inkWash: inkWash ?? this.inkWash,
    );
  }

  @override
  OmseoPalette lerp(ThemeExtension<OmseoPalette>? other, double t) {
    if (other is! OmseoPalette) return this;
    return OmseoPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      beadEmpty: Color.lerp(beadEmpty, other.beadEmpty, t)!,
      inkWash: Color.lerp(inkWash, other.inkWash, t)!,
    );
  }
}

extension OmseoThemeContext on BuildContext {
  OmseoPalette get omseoColors =>
      Theme.of(this).extension<OmseoPalette>() ?? OmseoPalette.hanji;
}
