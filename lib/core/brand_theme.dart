import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/crimped_border.dart';
import 'package:sari_scan/core/motion.dart';

/// The Sari Scan look, taken from the app icon: a coffee brown snack pack with
/// crimped edges. Gold is the accent, used for prices and the main action.
///
/// Pages read colors from [ColorScheme] roles:
/// - `tertiaryContainer`: gold, for prices and the main action
/// - `primary`: coffee brown, for the brand and plain controls
/// - `secondary`: blue, for payments (bayad) and settled balances
/// - `error`: brick red, for debts (utang) and deleting
///
/// `secondaryContainer` is a neutral tan, not a blue.
abstract final class BrandTheme {
  static const controlRadius = BorderRadius.all(Radius.circular(12));
  static const cardRadius = BorderRadius.all(Radius.circular(16));

  static final ThemeData light = _build(
    _lightScheme,
    header: const Color(0xFF5A3020),
  );

  static final ThemeData dark = _build(
    _darkScheme,
    header: const Color(0xFF3F2519),
  );

  /// Fill for buttons that record a payment (bayad).
  static ButtonStyle bayadButton(ColorScheme scheme) => FilledButton.styleFrom(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
      );

  /// Fill for buttons that record a debt (utang) or delete for good.
  static ButtonStyle utangButton(ColorScheme scheme) => FilledButton.styleFrom(
        backgroundColor: scheme.error,
        foregroundColor: scheme.onError,
      );

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF6E3D26),
    onPrimary: Color(0xFFFFF6E8),
    primaryContainer: Color(0xFFF3DFCB),
    onPrimaryContainer: Color(0xFF3B1D10),
    secondary: Color(0xFF33617F),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF1E2CC),
    onSecondaryContainer: Color(0xFF4A2C18),
    tertiary: Color(0xFFBF7A26),
    onTertiary: Color(0xFF2E1A10),
    tertiaryContainer: Color(0xFFF3B95F),
    onTertiaryContainer: Color(0xFF2E1A10),
    error: Color(0xFFA63A28),
    onError: Colors.white,
    errorContainer: Color(0xFFFBE6DC),
    onErrorContainer: Color(0xFF6A1F12),
    surface: Color(0xFFFFFAF2),
    onSurface: Color(0xFF2E1A10),
    onSurfaceVariant: Color(0xFF6B5546),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Color(0xFFF8EFE2),
    surfaceContainerHigh: Color(0xFFF4E9D9),
    surfaceContainerHighest: Color(0xFFEFE1CE),
    outline: Color(0xFF927B69),
    outlineVariant: Color(0xFFE2D3C1),
    inverseSurface: Color(0xFF3D2418),
    onInverseSurface: Color(0xFFFBF0E2),
    inversePrimary: Color(0xFFF3B95F),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFE3BC9A),
    onPrimary: Color(0xFF3B1D10),
    primaryContainer: Color(0xFF5A3522),
    onPrimaryContainer: Color(0xFFF7DFCB),
    secondary: Color(0xFF9CC4DE),
    onSecondary: Color(0xFF0F2F43),
    secondaryContainer: Color(0xFF46352A),
    onSecondaryContainer: Color(0xFFF0DECB),
    tertiary: Color(0xFFE9B35C),
    onTertiary: Color(0xFF2E1A10),
    tertiaryContainer: Color(0xFFE3AC52),
    onTertiaryContainer: Color(0xFF2B190C),
    error: Color(0xFFF0A793),
    onError: Color(0xFF4F150A),
    errorContainer: Color(0xFF4A2A20),
    onErrorContainer: Color(0xFFFBDDD2),
    surface: Color(0xFF1A1411),
    onSurface: Color(0xFFF2E6DA),
    onSurfaceVariant: Color(0xFFC7B3A3),
    surfaceContainerLowest: Color(0xFF130E0B),
    surfaceContainerLow: Color(0xFF261D18),
    surfaceContainer: Color(0xFF2B211B),
    surfaceContainerHigh: Color(0xFF342821),
    surfaceContainerHighest: Color(0xFF3E3028),
    outline: Color(0xFF9A8474),
    outlineVariant: Color(0xFF4A3A30),
    inverseSurface: Color(0xFFF2E6DA),
    onInverseSurface: Color(0xFF2E1A10),
    inversePrimary: Color(0xFF8A4B1F),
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
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: _QuickPageTransitions(),
      }),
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
        // Dark gold shows on both the page and the brown header.
        focusedBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: scheme.tertiary, width: 3),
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

/// Android's own page transition, back gesture preview included, but quicker:
/// opening Scan and a customer are the most repeated moves in the app.
class _QuickPageTransitions extends PredictiveBackPageTransitionsBuilder {
  const _QuickPageTransitions();

  @override
  Duration get transitionDuration => Motion.page;
}
