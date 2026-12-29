import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/core/crimped_border.dart';

/// WCAG AA minimum for normal-size text.
const _minTextContrast = 4.5;

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final (name, theme) in [
    ('light', BrandTheme.light),
    ('dark', BrandTheme.dark),
  ]) {
    test('$name theme text is readable on its backgrounds', () {
      final c = theme.colorScheme;
      final pairs = {
        'header': (
          theme.appBarTheme.foregroundColor!,
          theme.appBarTheme.backgroundColor!,
        ),
        'bayad button': (c.onPrimary, c.primary),
        'utang button': (c.onError, c.error),
        'debt header': (Colors.white, BrandTheme.debtHeader(c)),
        'primary container': (c.onPrimaryContainer, c.primaryContainer),
        'price tag': (c.onTertiaryContainer, c.tertiaryContainer),
        'body on page': (c.onSurface, c.surface),
        'muted on page': (c.onSurfaceVariant, c.surface),
        'muted on card': (c.onSurfaceVariant, c.surfaceContainerLow),
        'bayad on page': (c.primary, c.surface),
        'bayad on card': (c.primary, c.surfaceContainerLow),
        'utang on page': (c.error, c.surface),
        'utang on card': (c.error, c.surfaceContainerLow),
        'snackbar': (c.onInverseSurface, c.inverseSurface),
        'snackbar action': (c.inversePrimary, c.inverseSurface),
      };

      pairs.forEach((label, pair) {
        expect(
            _contrast(pair.$1, pair.$2), greaterThanOrEqualTo(_minTextContrast),
            reason: label);
      });
    });
  }

  group('CrimpedBorder', () {
    const rect = Rect.fromLTWH(10, 20, 120, 60);

    test('keeps its teeth inside the bounds', () {
      expect(const CrimpedBorder().getOuterPath(rect).getBounds(), rect);
    });

    test('bottom overhang hangs its teeth below the bounds', () {
      final bounds =
          const CrimpedBorder.bottomOverhang().getOuterPath(rect).getBounds();
      expect(bounds.top, rect.top);
      expect(bounds.bottom, rect.bottom + CrimpedBorder.depth);
    });

    test('top overhang raises its teeth above the bounds', () {
      final bounds =
          const CrimpedBorder.topOverhang().getOuterPath(rect).getBounds();
      expect(bounds.top, rect.top - CrimpedBorder.depth);
      expect(bounds.bottom, rect.bottom);
    });
  });
}
