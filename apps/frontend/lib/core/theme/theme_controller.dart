import 'package:flutter/material.dart';

import '../storage/token_storage.dart';
import 'accent_color.dart';

class ThemeController extends ChangeNotifier {
  final TokenStorage tokenStorage;
  ThemeMode themeMode = ThemeMode.system;
  AccentColor accentColor = AccentColor.indigo;

  ThemeController(this.tokenStorage);

  Future<void> restore() async {
    final values = await Future.wait([
      tokenStorage.getThemeMode(),
      tokenStorage.getAccentColor(),
    ]);
    switch (values[0]) {
      case 'light':
        themeMode = ThemeMode.light;
        break;
      case 'dark':
        themeMode = ThemeMode.dark;
        break;
      default:
        themeMode = ThemeMode.system;
    }
    accentColor = AccentColor.values.firstWhere(
      (color) => color.name == values[1],
      orElse: () => AccentColor.indigo,
    );
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await tokenStorage.saveThemeMode(
      mode == ThemeMode.light
          ? 'light'
          : mode == ThemeMode.dark
          ? 'dark'
          : 'system',
    );
    themeMode = mode;
    notifyListeners();
  }

  Future<void> setAccentColor(AccentColor color) async {
    await tokenStorage.saveAccentColor(color.name);
    accentColor = color;
    notifyListeners();
  }
}
