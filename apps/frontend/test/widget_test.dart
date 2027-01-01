import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/storage/token_storage.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/features/auth/auth_controller.dart';
import 'package:frontend/features/auth/presentation/login_screen.dart';

void main() {
  testWidgets('Login screen validates required fields', (tester) async {
    final controller = AuthController(TokenStorage());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(authController: controller),
      ),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    controller.dispose();
  });
}
