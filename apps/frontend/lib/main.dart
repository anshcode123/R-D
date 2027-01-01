import 'package:flutter/material.dart';

import 'core/network/api_connection_test_screen.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const RndInventoryApp());
}

class RndInventoryApp extends StatelessWidget {
  const RndInventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'R&D Inventory Management',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const ApiConnectionTestScreen(),
    );
  }
}