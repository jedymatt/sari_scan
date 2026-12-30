import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_scan/components/change_highlight.dart';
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
      final changedRow = Color.alphaBlend(
        c.tertiaryContainer.withValues(alpha: ChangeHighlight.strongestTint),
        c.surface,
      );
      final pairs = {
        'header': (
          theme.appBarTheme.foregroundColor!,
          theme.appBarTheme.backgroundColor!,
        ),
        'bayad button': (c.onSecondary, c.secondary),
        'utang button': (c.onError, c.error),
        'primary': (c.onPrimary, c.primary),
        'primary on page': (c.primary, c.surface),
        'neutral button': (c.onSecondaryContainer, c.secondaryContainer),
        'owed on balance card': (c.error, c.errorContainer),
        'body on owed card': (c.onSurface, c.errorContainer),
        'settled on balance card': (c.secondary, c.surfaceContainerHigh),
        'primary container': (c.onPrimaryContainer, c.primaryContainer),
        'price tag': (c.onTertiaryContainer, c.tertiaryContainer),
        'body on page': (c.onSurface, c.surface),
        'muted on page': (c.onSurfaceVariant, c.surface),
        'muted on card': (c.onSurfaceVariant, c.surfaceContainerLow),
        'bayad on page': (c.secondary, c.surface),
        'bayad on card': (c.secondary, c.surfaceContainerLow),
        'utang on page': (c.error, c.surface),
        'utang on card': (c.error, c.surfaceContainerLow),
        'utang on changed row': (c.error, changedRow),
        'bayad on changed row': (c.secondary, changedRow),
        'muted on changed row': (c.onSurfaceVariant, changedRow),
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
