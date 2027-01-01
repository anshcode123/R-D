import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/presentation/auth_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const RndInventoryApp());
}

class RndInventoryApp extends StatefulWidget {
  const RndInventoryApp({super.key});

  @override
  State<RndInventoryApp> createState() => _RndInventoryAppState();
}

class _RndInventoryAppState extends State<RndInventoryApp> {
  late final TokenStorage _tokenStorage;
  late final AuthController _authController;
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _tokenStorage = TokenStorage();
    _authController = AuthController(_tokenStorage);
    _themeController = ThemeController(_tokenStorage);
    _themeController.restore();
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'R&D Inventory Management',
          theme: AppTheme.lightThemeFor(_themeController.accentColor),
          darkTheme: AppTheme.darkThemeFor(_themeController.accentColor),
          themeMode: _themeController.themeMode,
          home: AuthGate(
            authController: _authController,
            themeController: _themeController,
          ),
        );
      },
    );
  }
}
