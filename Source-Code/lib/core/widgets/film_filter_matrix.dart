import 'package:material_ui/material_ui.dart';

import '../../data/models/photo_edit_params.dart';

/// Builds a 4x5 ColorFilter matrix for real-time non-destructive image grading.
abstract final class FilmFilterMatrix {
  static List<double> identity() => const <double>[
        1, 0, 0, 0, 0, //
        0, 1, 0, 0, 0, //
        0, 0, 1, 0, 0, //
        0, 0, 0, 1, 0, //
      ];

  static List<double> build(PhotoEditParams edits) {
    final brightness = edits.brightness * 120.0; // offset in -60..60
    final contrast = 1.0 + edits.contrast * 0.9; // 0.55..1.45
    final sat = (1.0 + edits.saturation).clamp(0.0, 2.0);
    final warmth = edits.warmth;
    final fade = edits.fade.clamp(0.0, 0.5);

    // 1. Saturation matrix (ITU-R BT.709 luminance weights)
    final invSat = 1.0 - sat;
    final rW = 0.2126 * invSat;
    final gW = 0.7152 * invSat;
    final bW = 0.0722 * invSat;

    // 2. Warmth shifts R up, B down (or vice versa)
    final rScale = (1.0 + warmth * 0.16).clamp(0.7, 1.3);
    final gScale = (1.0 + warmth * 0.02).clamp(0.85, 1.15);
    final bScale = (1.0 - warmth * 0.18).clamp(0.65, 1.35);

    // 3. Contrast pivot around 128 + brightness shift + lifted fade blacks
    final cOffset = 128.0 * (1.0 - contrast) + brightness;
    final fadeLift = fade * 48.0;
    final fadeScale = 1.0 - fade * 0.22;

    double m(double base, double channelScale) =>
        base * contrast * channelScale * fadeScale;

    final tx = cOffset + fadeLift;

    return <double>[
      m(rW + sat, rScale), m(gW, rScale), m(bW, rScale), 0, tx + warmth * 12.0,
      m(rW, gScale), m(gW + sat, gScale), m(bW, gScale), 0, tx,
      m(rW, bScale), m(gW, bScale), m(bW + sat, bScale), 0, tx - warmth * 12.0,
      0, 0, 0, 1, 0,
    ];
  }

  static ColorFilter? colorFilter(PhotoEditParams edits) {
    if (!edits.isEdited) return null;
    return ColorFilter.matrix(build(edits));
  }
}
