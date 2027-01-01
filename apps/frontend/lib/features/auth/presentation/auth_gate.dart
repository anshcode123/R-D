import 'package:flutter/material.dart';

import '../../../core/theme/theme_controller.dart';
import '../../navigation/app_navigation_shell.dart';
import '../auth_controller.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  final AuthController authController;
  final ThemeController themeController;

  const AuthGate({
    super.key,
    required this.authController,
    required this.themeController,
  });

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.authController.restoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.authController,
      builder: (context, _) {
        switch (widget.authController.status) {
          case AuthStatus.restoring:
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          case AuthStatus.unauthenticated:
            return LoginScreen(authController: widget.authController);
          case AuthStatus.authenticated:
            return AppNavigationShell(
              authController: widget.authController,
              themeController: widget.themeController,
            );
        }
      },
    );
  }
}
