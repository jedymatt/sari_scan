import 'package:flutter/material.dart';
import 'package:sari_scan/core/crimped_border.dart';

/// The Sari Scan look, taken from the app icon: a teal snack pack with crimped
/// edges. Mango is the accent, used for prices and the main action.
///
/// Pages read colors from [ColorScheme] roles:
/// - `tertiaryContainer`: mango, for prices and the main action
/// - `primary`: teal, for payments (bayad) and settled balances
/// - `error`: chili red, for debts (utang) and deleting
abstract final class BrandTheme {
  static const controlRadius = BorderRadius.all(Radius.circular(12));
  static const cardRadius = BorderRadius.all(Radius.circular(16));

  static final ThemeData light = _build(
    _lightScheme,
    header: const Color(0xFF0B7A77),
  );

  static final ThemeData dark = _build(
    _darkScheme,
    header: const Color(0xFF0A4644),
  );

  /// Header behind the balance of a customer who still owes.
  static Color debtHeader(ColorScheme scheme) =>
      scheme.brightness == Brightness.light
          ? scheme.error
          : scheme.errorContainer;

  /// Fill for buttons that record a payment (bayad).
  static ButtonStyle tealButton(ColorScheme scheme) => FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      );

  /// Fill for buttons that record a debt (utang) or delete for good.
  static ButtonStyle chiliButton(ColorScheme scheme) => FilledButton.styleFrom(
        backgroundColor: scheme.error,
        foregroundColor: scheme.onError,
      );

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0B7A77),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFCBEAE7),
    onPrimaryContainer: Color(0xFF053F3D),
    secondary: Color(0xFF3F6462),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFDAE9E7),
    onSecondaryContainer: Color(0xFF1B3A39),
    tertiary: Color(0xFF835500),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFFFC845),
    onTertiaryContainer: Color(0xFF3A2600),
    error: Color(0xFFB8321A),
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD2),
    onErrorContainer: Color(0xFF5E1407),
    surface: Color(0xFFF3F8F7),
    onSurface: Color(0xFF132221),
    onSurfaceVariant: Color(0xFF4A5E5C),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Color(0xFFECF3F2),
    surfaceContainerHigh: Color(0xFFE6EFED),
    surfaceContainerHighest: Color(0xFFDFEAE8),
    outline: Color(0xFF6E8280),
    outlineVariant: Color(0xFFCBD9D7),
    inverseSurface: Color(0xFF1D3533),
    onInverseSurface: Color(0xFFEAF4F2),
    inversePrimary: Color(0xFFFFC845),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF6FD3CD),
    onPrimary: Color(0xFF003735),
    primaryContainer: Color(0xFF0F504D),
    onPrimaryContainer: Color(0xFFC3F0EC),
    secondary: Color(0xFFA9CBC8),
    onSecondary: Color(0xFF123533),
    secondaryContainer: Color(0xFF294B49),
    onSecondaryContainer: Color(0xFFCFE6E4),
    tertiary: Color(0xFFFFC845),
    onTertiary: Color(0xFF3A2600),
    tertiaryContainer: Color(0xFFF2B830),
    onTertiaryContainer: Color(0xFF332100),
    error: Color(0xFFFFB4A3),
    onError: Color(0xFF5E1407),
    errorContainer: Color(0xFF7D2512),
    onErrorContainer: Color(0xFFFFDAD2),
    surface: Color(0xFF0B1716),
    onSurface: Color(0xFFDDE8E6),
    onSurfaceVariant: Color(0xFFA9BCBA),
    surfaceContainerLowest: Color(0xFF071110),
    surfaceContainerLow: Color(0xFF132422),
    surfaceContainer: Color(0xFF172A28),
    surfaceContainerHigh: Color(0xFF1D3230),
    surfaceContainerHighest: Color(0xFF263D3B),
    outline: Color(0xFF7F9593),
    outlineVariant: Color(0xFF2F4644),
    inverseSurface: Color(0xFFDDE8E6),
    onInverseSurface: Color(0xFF132221),
    inversePrimary: Color(0xFF075D5A),
  );

  static const _pressedOpacity = 0.12;

  static ThemeData _build(ColorScheme scheme, {required Color header}) {
    const onHeader = Colors.white;
    const controlShape = RoundedRectangleBorder(borderRadius: controlRadius);
    const buttonSize = Size(64, 52);
    const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      highlightColor: scheme.primary.withValues(alpha: _pressedOpacity),
      splashColor: scheme.primary.withValues(alpha: _pressedOpacity),
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(fontWeight: FontWeight.w800),
        headlineMedium:
            text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        headlineSmall:
            text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: header,
        foregroundColor: onHeader,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const CrimpedBorder.bottomOverhang(),
        titleTextStyle: text.titleLarge?.copyWith(
          color: onHeader,
          // Theme text styles carry no size until they are localized.
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: const OutlineInputBorder(borderRadius: controlRadius),
        enabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: scheme.outline),
        ),
        // Mango shows on both the page and the teal header; teal would not.
        focusedBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: scheme.tertiaryContainer, width: 3),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.tertiaryContainer,
          foregroundColor: scheme.onTertiaryContainer,
          minimumSize: buttonSize,
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
          textStyle: buttonText,
          side: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.secondaryContainer,
          selectedForegroundColor: scheme.onSecondaryContainer,
          side: BorderSide(color: scheme.outline),
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        position: PopupMenuPosition.under,
        shape: RoundedRectangleBorder(
          borderRadius: controlRadius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
        shape: controlShape,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    );
  }
}
