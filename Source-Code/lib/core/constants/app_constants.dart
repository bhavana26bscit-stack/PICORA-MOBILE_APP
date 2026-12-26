import 'package:material_ui/material_ui.dart';

/// Shared constants, cultural heritage categories, editing presets, and ratios.
abstract final class AppConstants {
  static const String appName = 'PICORA – Culture & Heritage';
  static const String appShortName = 'PICORA';
  static const String appSubtitle = 'Culture & Heritage';
  static const String appTagline = 'Explore traditions. Preserve living heritage.';
  static const String appVersion = '2.0.0';

  static const List<String> photoCategories = [
    'All',
    'Dance',
    'Music',
    'Festivals',
    'Clothing',
    'Paintings',
    'Sculptures',
    'Handicrafts',
    'Architecture',
  ];

  static const List<String> moodTags = [
    'UNESCO Heritage',
    'Classical Art',
    'Ancient Craft',
    'Chola Era',
    'Sacred Ritual',
    'Handloom',
    'Mughal Era',
    'Living Tradition',
  ];

  static const List<FilmPreset> filmPresets = [
    FilmPreset(
      id: 'original',
      name: 'Original',
      subtitle: 'Archival tone',
      badgeColor: Color(0xFF9A968E),
      brightness: 0,
      contrast: 0,
      saturation: 0,
      warmth: 0,
      fade: 0,
      vignette: 0,
    ),
    FilmPreset(
      id: 'portra',
      name: 'Heritage Warm',
      subtitle: 'Golden stone & silk',
      badgeColor: Color(0xFFD4895A),
      brightness: 0.04,
      contrast: 0.06,
      saturation: 0.12,
      warmth: 0.18,
      fade: 0.08,
      vignette: 0.08,
    ),
    FilmPreset(
      id: 'noir',
      name: 'Archive B&W',
      subtitle: 'Classic museum monochrome',
      badgeColor: Color(0xFF2B2B29),
      brightness: 0.02,
      contrast: 0.28,
      saturation: -1.0,
      warmth: 0.0,
      fade: 0.06,
      vignette: 0.22,
    ),
    FilmPreset(
      id: 'cine',
      name: 'Twilight Blue',
      subtitle: 'Deep stone shadows',
      badgeColor: Color(0xFF3E6478),
      brightness: -0.02,
      contrast: 0.16,
      saturation: 0.05,
      warmth: -0.22,
      fade: 0.10,
      vignette: 0.18,
    ),
    FilmPreset(
      id: 'golden',
      name: 'Diya Glow',
      subtitle: 'Festive brass radiance',
      badgeColor: Color(0xFFD1933A),
      brightness: 0.06,
      contrast: 0.08,
      saturation: 0.18,
      warmth: 0.34,
      fade: 0.04,
      vignette: 0.10,
    ),
    FilmPreset(
      id: 'fade',
      name: 'Parchment',
      subtitle: 'Soft manuscript matte',
      badgeColor: Color(0xFF8C8177),
      brightness: 0.05,
      contrast: -0.14,
      saturation: -0.18,
      warmth: 0.08,
      fade: 0.32,
      vignette: 0.05,
    ),
    FilmPreset(
      id: 'sage',
      name: 'Bronze Patina',
      subtitle: 'Aged temple metal',
      badgeColor: Color(0xFF2E5B4F),
      brightness: 0.01,
      contrast: 0.04,
      saturation: -0.16,
      warmth: -0.08,
      fade: 0.14,
      vignette: 0.12,
    ),
    FilmPreset(
      id: 'velvet',
      name: 'Crimson Silk',
      subtitle: 'Rich textile depth',
      badgeColor: Color(0xFF8D3E2C),
      brightness: -0.04,
      contrast: 0.24,
      saturation: 0.22,
      warmth: 0.10,
      fade: 0.0,
      vignette: 0.26,
    ),
  ];

  static const List<AspectOption> aspectOptions = [
    AspectOption(id: 'free', label: 'Original', ratio: null),
    AspectOption(id: '1:1', label: '1:1', ratio: 1.0),
    AspectOption(id: '4:5', label: '4:5', ratio: 4 / 5),
    AspectOption(id: '4:3', label: '4:3', ratio: 4 / 3),
    AspectOption(id: '16:9', label: '16:9', ratio: 16 / 9),
  ];
}

class FilmPreset {
  const FilmPreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.badgeColor,
    required this.brightness,
    required this.contrast,
    required this.saturation,
    required this.warmth,
    required this.fade,
    required this.vignette,
  });

  final String id;
  final String name;
  final String subtitle;
  final Color badgeColor;
  final double brightness;
  final double contrast;
  final double saturation;
  final double warmth;
  final double fade;
  final double vignette;
}

class AspectOption {
  const AspectOption({
    required this.id,
    required this.label,
    required this.ratio,
  });

  final String id;
  final String label;
  final double? ratio;
}
