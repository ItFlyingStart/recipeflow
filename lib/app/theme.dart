import 'package:material_ui/material_ui.dart';

/// The terracotta and sage of the design are too light for text, so [light]
/// uses darker versions of both. A test checks the contrast.
abstract final class AppTheme {
  static const cornerRadius = 16.0;

  /// Decoration only: too light for text.
  static const gold = Color(0xFFD6A34A);

  static final light = _build(
    ColorScheme.fromSeed(seedColor: const Color(0xFFC86A35)).copyWith(
      primary: const Color(0xFF984718),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFF3D9C8),
      onPrimaryContainer: const Color(0xFF5A2709),
      secondary: const Color(0xFF55674E),
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFDCE4D6),
      onSecondaryContainer: const Color(0xFF2C3827),
      surface: const Color(0xFFFAF6EF),
      onSurface: const Color(0xFF292824),
      onSurfaceVariant: const Color(0xFF5C554B),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFFFDF9),
      surfaceContainer: const Color(0xFFF1E9DD),
      surfaceContainerHigh: const Color(0xFFEDE4D7),
      surfaceContainerHighest: const Color(0xFFE8DED0),
      outline: const Color(0xFF857A6B),
      outlineVariant: const Color(0xFFD8CCBA),
    ),
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: const Color(0xFFC86A35),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFF0A578),
      onPrimary: const Color(0xFF45200A),
      primaryContainer: const Color(0xFF6A3415),
      onPrimaryContainer: const Color(0xFFFBDFCF),
      secondary: const Color(0xFFB4C4AB),
      onSecondary: const Color(0xFF243020),
      secondaryContainer: const Color(0xFF3E4B38),
      onSecondaryContainer: const Color(0xFFDCE8D5),
      surface: const Color(0xFF1F1B17),
      onSurface: const Color(0xFFEFE7DB),
      onSurfaceVariant: const Color(0xFFCDC2B2),
      surfaceContainerLowest: const Color(0xFF191512),
      surfaceContainerLow: const Color(0xFF2A2520),
      surfaceContainer: const Color(0xFF2E2923),
      surfaceContainerHigh: const Color(0xFF37312A),
      surfaceContainerHighest: const Color(0xFF423A32),
      outline: const Color(0xFF9C907F),
      outlineVariant: const Color(0xFF50473C),
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, fontFamily: 'Inter');
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(cornerRadius),
    );
    // The serif is small for its size, so headings are a step larger.
    TextStyle? serif(TextStyle? style, double size) => style?.copyWith(
      fontFamily: 'Cormorant Garamond',
      fontWeight: FontWeight.w600,
      fontSize: size,
      height: 1.15,
      letterSpacing: 0,
    );
    final text = base.textTheme;
    final textTheme = text.copyWith(
      displaySmall: serif(text.displaySmall, 40),
      headlineLarge: serif(text.headlineLarge, 36),
      headlineMedium: serif(text.headlineMedium, 32),
      headlineSmall: serif(text.headlineSmall, 28),
      titleLarge: serif(text.titleLarge, 26),
    );
    const buttonSize = Size(64, 52);
    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: rounded,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: buttonSize, shape: rounded),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: rounded,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
