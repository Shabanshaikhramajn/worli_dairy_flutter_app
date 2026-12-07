import 'package:flutter/material.dart';

import 'app_colors.dart';

const Color kBrand = Color(0xFF2F5BEA);
const Color kBrandTeal = Color(0xFF1FB6E8);
const Color kAccent = Color(0xFFFFB020); // warm amber for rewards and offers

LinearGradient brandGradient([Alignment begin = Alignment.topLeft, Alignment end = Alignment.bottomRight]) =>
    LinearGradient(begin: begin, end: end, colors: const [Color(0xFF3B4FE0), Color(0xFF2F8BEA), Color(0xFF1FB6E8)]);

const PageTransitionsTheme _transitions = PageTransitionsTheme(builders: {
  TargetPlatform.android: ZoomPageTransitionsBuilder(),
  TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
  TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
});

/// Plus Jakarta Sans for English; Hind for Hindi, because it carries Devanagari and Latin glyphs that sit well together.
/// Both are bundled in assets/fonts (SIL Open Font License), so nothing is downloaded at run time.
TextTheme _fontFor(Locale locale, TextTheme base) => base.apply(fontFamily: locale.languageCode == 'hi' ? 'Hind' : 'PlusJakartaSans');

ThemeData buildTheme({required Brightness brightness, required Locale locale}) {
  final dark = brightness == Brightness.dark;
  final tokens = dark ? AppColors.dark : AppColors.light;
  final scheme = ColorScheme.fromSeed(seedColor: kBrand, brightness: brightness).copyWith(
    surface: tokens.surface,
    primary: dark ? const Color(0xFF8AA4FF) : kBrand,
  );
  final base = ThemeData(brightness: brightness, useMaterial3: true, colorScheme: scheme);
  final textTheme = _fontFor(locale, base.textTheme).apply(bodyColor: dark ? const Color(0xFFE6EBF5) : const Color(0xFF0F172A), displayColor: dark ? Colors.white : const Color(0xFF0F172A));

  return base.copyWith(
    extensions: [tokens],
    iconTheme: const IconThemeData(size: 26),
    visualDensity: VisualDensity.standard,
    textTheme: textTheme,
    scaffoldBackgroundColor: tokens.background,
    pageTransitionsTheme: _transitions,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: tokens.background,
      foregroundColor: scheme.onSurface,
      titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    // Light cards float on a soft blue shadow; dark cards use a hairline border instead.
    cardTheme: CardThemeData(
      color: tokens.surface,
      elevation: dark ? 0 : 3,
      shadowColor: kBrand.withAlpha(40),
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: dark ? BorderSide(color: tokens.border) : BorderSide.none),
    ),
    listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4)),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: tokens.surface,
      indicatorColor: scheme.primary.withAlpha(36),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.all(textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      filled: true,
      fillColor: tokens.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: tokens.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: tokens.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: scheme.primary, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(58),
        elevation: 0,
        textStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        side: BorderSide(color: tokens.border),
        textStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: ChipThemeData(
      side: BorderSide(color: tokens.border),
      backgroundColor: tokens.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: textTheme.labelLarge,
    ),
    dividerTheme: DividerThemeData(color: tokens.border, space: 24),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: tokens.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
  );
}

/// The rider app is always dark: it is used outdoors, early in the morning, one-handed.
ThemeData buildRiderTheme(Locale locale) {
  final t = buildTheme(brightness: Brightness.dark, locale: locale);
  return t.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(60),
        textStyle: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(60),
        side: BorderSide(color: AppColors.dark.border),
        textStyle: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}
