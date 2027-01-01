
import 'package:flutter/material.dart';

import 'app_button.dart';
import 'app_card.dart';
import 'app_text_field.dart';

class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('R&D Inventory Management'),
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Design System Preview',
                  style: theme.textTheme.headlineMedium,
                ),

                const SizedBox(height: 8),

                Text(
                  'Testing our application theme and components.',
                  style: theme.textTheme.bodyMedium,
                ),

                const SizedBox(height: 24),

                const AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Inventory',
                        style: TextStyle(fontSize: 14),
                      ),
                      SizedBox(height: 12),
                      Text(
                        '250',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                AppTextField(
                  label: 'Search inventory',
                  hint: 'Enter item name',
                  prefixIcon: Icons.search,
                ),

                const SizedBox(height: 20),

                AppButton(
                  text: 'Add Inventory',
                  icon: Icons.add,
                  onPressed: () {},
                ),

                const SizedBox(height: 20),

                const AppCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    ),
                    title: Text('Theme is working'),
                    subtitle: Text(
                      'Reusable components are ready.',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
