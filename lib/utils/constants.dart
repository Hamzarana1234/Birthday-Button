import 'package:material_ui/material_ui.dart';

class CardThemeOption {
  const CardThemeOption({
    required this.name,
    required this.colors,
    required this.accent,
  });

  final String name;
  final List<Color> colors;
  final Color accent;
}

const cardThemes = <CardThemeOption>[
  CardThemeOption(
    name: 'Pink Party',
    colors: [Color(0xFFFF5F9E), Color(0xFF8D55D9), Color(0xFFFFAFCC)],
    accent: Color(0xFFFFD166),
  ),
  CardThemeOption(
    name: 'Royal Blue',
    colors: [Color(0xFF113A70), Color(0xFF346BC0), Color(0xFF72C6EF)],
    accent: Color(0xFFFFD166),
  ),
  CardThemeOption(
    name: 'Golden Luxury',
    colors: [Color(0xFF40250E), Color(0xFF98702A), Color(0xFFDAAF55)],
    accent: Color(0xFFFFE6A7),
  ),
  CardThemeOption(
    name: 'Pastel Cute',
    colors: [Color(0xFF8FCFC3), Color(0xFFFFB8C6), Color(0xFFFFE5AA)],
    accent: Color(0xFFFEFFF2),
  ),
];

const pageGutter = 20.0;
