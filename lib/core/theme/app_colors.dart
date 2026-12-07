import 'package:flutter/material.dart';

/// Design tokens that are not part of Material's ColorScheme. Every screen reads colours from here
/// (never hard-coded), which is what makes the light and dark themes both look right.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.muted,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.successSoft,
    required this.warningSoft,
    required this.dangerSoft,
    required this.infoSoft,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  final Color background, surface, surfaceAlt, border, muted;
  final Color success, warning, danger, info;
  final Color successSoft, warningSoft, dangerSoft, infoSoft;
  final Color shimmerBase, shimmerHighlight;

  static const AppColors light = AppColors(
    background: Color(0xFFF2F5FC),
    surface: Colors.white,
    surfaceAlt: Color(0xFFE8EEFB),
    border: Color(0xFFE1E8F5),
    muted: Color(0xFF6B7794),
    success: Color(0xFF0E9F6E),
    warning: Color(0xFFE08A00),
    danger: Color(0xFFE5484D),
    info: Color(0xFF2F5BEA),
    successSoft: Color(0xFFD9F7EA),
    warningSoft: Color(0xFFFFEFCC),
    dangerSoft: Color(0xFFFFE1E2),
    infoSoft: Color(0xFFDFE7FF),
    shimmerBase: Color(0xFFE5E9F0),
    shimmerHighlight: Color(0xFFF7F9FC),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF080D1A),
    surface: Color(0xFF111A2E),
    surfaceAlt: Color(0xFF1A2542),
    border: Color(0xFF243256),
    muted: Color(0xFF94A3B8),
    success: Color(0xFF34D399),
    warning: Color(0xFFFFB84D),
    danger: Color(0xFFFF7A7F),
    info: Color(0xFF7C9BFF),
    successSoft: Color(0xFF12372A),
    warningSoft: Color(0xFF3B2F0B),
    dangerSoft: Color(0xFF3F1D1D),
    infoSoft: Color(0xFF14284D),
    shimmerBase: Color(0xFF1B2640),
    shimmerHighlight: Color(0xFF2A3860),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => t < 0.5 ? this : (other as AppColors? ?? this);
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>() ?? AppColors.light;
  ColorScheme get scheme => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
