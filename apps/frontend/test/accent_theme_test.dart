import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/accent_color.dart';
import 'package:frontend/core/theme/app_theme.dart';

void main() {
  test('every accent creates coordinated light and dark Material themes', () {
    expect(AccentColor.values, hasLength(10));

    for (final accent in AccentColor.values) {
      final light = AppTheme.lightThemeFor(accent);
      final dark = AppTheme.darkThemeFor(accent);

      expect(light.useMaterial3, isTrue);
      expect(dark.useMaterial3, isTrue);
      expect(light.colorScheme.brightness, Brightness.light);
      expect(dark.colorScheme.brightness, Brightness.dark);
      expect(
        light.colorScheme.primary,
        ColorScheme.fromSeed(
          seedColor: accent.color,
          brightness: Brightness.light,
        ).primary,
      );
      expect(
        dark.colorScheme.primary,
        ColorScheme.fromSeed(
          seedColor: accent.color,
          brightness: Brightness.dark,
        ).primary,
      );
      expect(light.appBarTheme.foregroundColor, light.colorScheme.primary);
      expect(dark.appBarTheme.foregroundColor, dark.colorScheme.primary);
    }
  });
}
