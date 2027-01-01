import 'package:flutter/material.dart';

import '../../../core/theme/theme_controller.dart';
import '../../../core/theme/accent_color.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/auth_controller.dart';

class SettingsScreen extends StatelessWidget {
  final ThemeController themeController;
  final AuthController authController;

  const SettingsScreen({
    super.key,
    required this.themeController,
    required this.authController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(28),
          children: [
            Text(
              'Settings',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 18),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ThemeMode>(
                    initialValue: themeController.themeMode,
                    decoration: const InputDecoration(labelText: 'Theme'),
                    items: const [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text('System'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text('Light'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text('Dark'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        themeController.setThemeMode(value);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Accent color',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose a color for buttons, navigation, and highlights.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final accent in AccentColor.values)
                        _AccentColorButton(
                          accentColor: accent,
                          selected: themeController.accentColor == accent,
                          onSelected: () =>
                              themeController.setAccentColor(accent),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _AccentPreview(accentColor: themeController.accentColor),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: authController.logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AccentColorButton extends StatelessWidget {
  final AccentColor accentColor;
  final bool selected;
  final VoidCallback onSelected;

  const _AccentColorButton({
    required this.accentColor,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final checkColor = accentColor.color.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;

    return Tooltip(
      message: accentColor.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${accentColor.label} accent color',
        child: InkWell(
          onTap: onSelected,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 3 : 1,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: accentColor.color,
                shape: BoxShape.circle,
              ),
              child: selected
                  ? Icon(Icons.check, size: 20, color: checkColor)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _AccentPreview extends StatelessWidget {
  final AccentColor accentColor;

  const _AccentPreview({required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton(onPressed: () {}, child: const Text('Preview button')),
          Icon(Icons.star_rounded, color: scheme.primary),
          Text(
            '${accentColor.label} accent preview',
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
