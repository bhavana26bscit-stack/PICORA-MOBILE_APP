import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Bespoke geometric Picora emblem: a rounded squircle frame enclosing a
/// stylized 6-blade camera aperture ring symbolizing curated light & focus.
class PicoraLogo extends StatelessWidget {
  const PicoraLogo({
    super.key,
    this.size = 76,
    this.inverted = false,
    this.rotation = 0,
  });

  /// Overall square width/height of the logo badge.
  final double size;

  /// When true, renders a luminous white badge with royal-blue aperture blades
  /// (ideal for dark sapphire splash backgrounds).
  final bool inverted;

  /// Optional subtle aperture rotation in radians (used in splash animation).
  final double rotation;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.285;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted ? Colors.white : null,
        gradient: inverted ? null : AppColors.brandGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: (inverted ? Colors.black : AppColors.royalBlue)
                .withValues(alpha: inverted ? 0.22 : 0.30),
            blurRadius: size * 0.32,
            spreadRadius: -size * 0.04,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Center(
        child: Transform.rotate(
          angle: rotation,
          child: SizedBox(
            width: size * 0.62,
            height: size * 0.62,
            child: CustomPaint(
              painter: _AperturePainter(
                color: inverted ? AppColors.royalBlue : Colors.white,
                accentColor: inverted
                    ? AppColors.skyAccent
                    : Colors.white.withValues(alpha: 0.72),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AperturePainter extends CustomPainter {
  _AperturePainter({required this.color, required this.accentColor});

  final Color color;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.48;
    final innerR = size.width * 0.20;

    // Outer precision lens ring
    canvas.drawCircle(
      center,
      outerR,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.075,
    );

    // Six sculpted aperture blade lines radiating tangentially from the center iris
    final bladePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.058
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 6; i++) {
      final a = (i * math.pi / 3) - math.pi / 6;
      final start = Offset(
        center.dx + math.cos(a) * innerR,
        center.dy + math.sin(a) * innerR,
      );
      final endAngle = a + 0.56;
      final end = Offset(
        center.dx + math.cos(endAngle) * (outerR * 0.94),
        center.dy + math.sin(endAngle) * (outerR * 0.94),
      );
      canvas.drawLine(start, end, bladePaint);
    }

    // Crisp inner iris highlight ring
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.055,
    );
  }

  @override
  bool shouldRepaint(covariant _AperturePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.accentColor != accentColor;
}
