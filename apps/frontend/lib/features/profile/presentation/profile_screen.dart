import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';
import '../../auth/auth_controller.dart';

class ProfileScreen extends StatelessWidget {
  final AuthController authController;

  const ProfileScreen({super.key, required this.authController});

  @override
  Widget build(BuildContext context) {
    final user = authController.currentUser;
    final accentColor = Theme.of(context).colorScheme.primary;

    return ListView(
      padding: const EdgeInsets.all(28),
      children: [
        Text(
          'Profile',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 18),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: accentColor.withValues(alpha: 0.12),
                child: Text(
                  user?.name.isNotEmpty == true
                      ? user!.name[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user?.name ?? '-',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text('Email: ${user?.email ?? '-'}'),
              Text('Role: ${user?.role ?? '-'}'),
            ],
          ),
        ),
      ],
    );
  }
}
