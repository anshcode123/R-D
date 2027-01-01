import 'package:flutter/material.dart';

enum AccentColor {
  blue('Blue', Color(0xFF2563EB)),
  green('Green', Color(0xFF16A34A)),
  pink('Pink', Color(0xFFDB2777)),
  purple('Purple', Color(0xFF9333EA)),
  orange('Orange', Color(0xFFEA580C)),
  red('Red', Color(0xFFDC2626)),
  yellow('Yellow', Color(0xFFCA8A04)),
  cyan('Cyan', Color(0xFF0891B2)),
  teal('Teal', Color(0xFF0D9488)),
  indigo('Indigo', Color(0xFF4F46E5));

  const AccentColor(this.label, this.color);

  final String label;
  final Color color;
}
