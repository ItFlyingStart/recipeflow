import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipeflow/app/theme.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  for (final theme in [AppTheme.light, AppTheme.dark]) {
    final c = theme.colorScheme;
    test('text is readable on every surface: ${c.brightness.name}', () {
      for (final surface in [
        c.surface,
        c.surfaceContainerLowest,
        c.surfaceContainerLow,
        c.surfaceContainer,
        c.surfaceContainerHigh,
        c.surfaceContainerHighest,
      ]) {
        for (final text in [
          c.onSurface,
          c.onSurfaceVariant,
          c.primary,
          c.secondary,
        ]) {
          expect(
            _contrast(text, surface),
            greaterThanOrEqualTo(4.5),
            reason: '$text on $surface',
          );
        }
      }
      for (final (text, background) in [
        (c.onPrimary, c.primary),
        (c.onPrimaryContainer, c.primaryContainer),
        (c.onSecondary, c.secondary),
        (c.onSecondaryContainer, c.secondaryContainer),
      ]) {
        expect(_contrast(text, background), greaterThanOrEqualTo(4.5));
      }
    });
  }
}
