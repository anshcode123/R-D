import 'package:flutter/material.dart';

import '../storage/token_storage.dart';

class ThemeController extends ChangeNotifier {
  final TokenStorage tokenStorage;
  ThemeMode themeMode = ThemeMode.system;

  ThemeController(this.tokenStorage);

  Future<void> restore() async {
    final value = await tokenStorage.getThemeMode();
    switch (value) {
      case 'light':
        themeMode = ThemeMode.light;
        break;
      case 'dark':
        themeMode = ThemeMode.dark;
        break;
      default:
        themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await tokenStorage.saveThemeMode(
      mode == ThemeMode.light
          ? 'light'
          : mode == ThemeMode.dark
              ? 'dark'
              : 'system',
    );
    notifyListeners();
  }
}
