import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Identifies each of the five primary navigation icons in PICORA – Culture & Heritage.
enum PicoraNavIconType { home, explore, gallery, saved, profile }

/// Bespoke, optically balanced 24x24 geometric vector icon with smooth
/// inactive (clean 1.85px outline) to active (duotone sapphire fill) transitions.
class PicoraNavIcon extends StatelessWidget {
  const PicoraNavIcon({
    super.key,
    required this.type,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    this.size = 22,
  });

  final PicoraNavIconType type;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: selected ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        final scale = 1.0 + (t * 0.08);
        return Transform.scale(
          scale: scale,
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _PicoraNavIconPainter(
                type: type,
                progress: t,
                activeColor: activeColor,
                inactiveColor: inactiveColor,
                isDark: context.isDark,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PicoraNavIconPainter extends CustomPainter {
  _PicoraNavIconPainter({
    required this.type,
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
    required this.isDark,
  });

  final PicoraNavIconType type;
  final double progress;
  final Color activeColor;
  final Color inactiveColor;
  final bool isDark;

  Color get _strokeColor =>
      Color.lerp(inactiveColor, activeColor, progress) ?? inactiveColor;

  Color get _cutoutColor =>
      isDark ? AppColors.darkSurface : AppColors.lightSurface;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    switch (type) {
      case PicoraNavIconType.home:
        _paintHome(canvas);
      case PicoraNavIconType.explore:
        _paintExplore(canvas);
      case PicoraNavIconType.gallery:
        _paintGallery(canvas);
      case PicoraNavIconType.saved:
        _paintSaved(canvas);
      case PicoraNavIconType.profile:
        _paintProfile(canvas);
    }

    canvas.restore();
  }

  /// Architectural pitched-roof gallery home with rounded arched doorway.
  void _paintHome(Canvas canvas) {
    final house = Path()
      ..moveTo(3.4, 10.6)
      ..quadraticBezierTo(10.8, 3.6, 12.0, 3.6)
      ..quadraticBezierTo(13.2, 3.6, 20.6, 10.6)
      ..quadraticBezierTo(21.2, 11.2, 20.8, 12.0)
      ..lineTo(20.0, 12.0)
      ..lineTo(20.0, 17.6)
      ..quadraticBezierTo(20.0, 20.6, 17.0, 20.6)
      ..lineTo(7.0, 20.6)
      ..quadraticBezierTo(4.0, 20.6, 4.0, 17.6)
      ..lineTo(4.0, 12.0)
      ..lineTo(3.2, 12.0)
      ..quadraticBezierTo(2.8, 11.2, 3.4, 10.6)
      ..close();

    final arch = Path()
      ..moveTo(9.4, 20.6)
      ..lineTo(9.4, 15.2)
      ..arcToPoint(
        const Offset(14.6, 15.2),
        radius: const Radius.circular(2.6),
      )
      ..lineTo(14.6, 20.6)
      ..close();

    if (progress > 0.01) {
      canvas.drawPath(
        house,
        Paint()
          ..color = activeColor.withValues(alpha: progress * 0.96)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        arch,
        Paint()
          ..color = _cutoutColor.withValues(alpha: progress)
          ..style = PaintingStyle.fill,
      );
    }

    if (progress < 0.99) {
      final stroke = Paint()
        ..color = _strokeColor.withValues(alpha: 1.0 - progress * 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.85
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(house, stroke);
      canvas.drawPath(
        Path()
          ..moveTo(9.5, 20.5)
          ..lineTo(9.5, 15.4)
          ..arcToPoint(
            const Offset(14.5, 15.4),
            radius: const Radius.circular(2.5),
          )
          ..lineTo(14.5, 20.5),
        stroke,
      );
    }
  }

  /// Precision compass dial with tilted 4-point diamond needle.
  void _paintExplore(Canvas canvas) {
    const center = Offset(12, 12);
    const radius = 8.9;

    // Slight gentle needle rotation on activation
    final needleAngle = (1.0 - progress) * -0.18;

    if (progress > 0.01) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = activeColor.withValues(alpha: progress * 0.96)
          ..style = PaintingStyle.fill,
      );
    }

    if (progress < 0.99) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = _strokeColor.withValues(alpha: 1.0 - progress * 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.85,
      );
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(needleAngle);
    canvas.translate(-center.dx, -center.dy);

    final needle = Path()
      ..moveTo(15.9, 8.1)
      ..lineTo(13.5, 13.5)
      ..lineTo(8.1, 15.9)
      ..lineTo(10.5, 10.5)
      ..close();

    if (progress > 0.01) {
      canvas.drawPath(
        needle,
        Paint()
          ..color = _cutoutColor.withValues(alpha: progress)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        center,
        1.1,
        Paint()
          ..color = activeColor.withValues(alpha: progress)
          ..style = PaintingStyle.fill,
      );
    } else {
      canvas.drawPath(
        needle,
        Paint()
          ..color = _strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.65
          ..strokeJoin = StrokeJoin.round,
      );
    }

    canvas.restore();
  }

  /// Layered museum art-frame icon for the Cultural Photography Gallery.
  void _paintGallery(Canvas canvas) {
    final backCard = RRect.fromRectAndRadius(
      const Rect.fromLTWH(5.4, 3.2, 15.2, 13.4),
      const Radius.circular(3.0),
    );
    final frontFrame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3.4, 6.4, 15.2, 14.0),
      const Radius.circular(3.2),
    );

    if (progress > 0.01) {
      canvas.drawRRect(
        backCard,
        Paint()
          ..color = activeColor.withValues(alpha: progress * 0.42)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        frontFrame,
        Paint()
          ..color = activeColor.withValues(alpha: progress * 0.96)
          ..style = PaintingStyle.fill,
      );
      // Museum landscape horizon + sun cutout
      canvas.drawCircle(
        const Offset(8.2, 11.2),
        1.55,
        Paint()
          ..color = _cutoutColor.withValues(alpha: progress)
          ..style = PaintingStyle.fill,
      );
      final ridge = Path()
        ..moveTo(5.6, 17.8)
        ..lineTo(9.8, 13.4)
        ..lineTo(12.2, 15.8)
        ..lineTo(14.3, 13.9)
        ..lineTo(16.6, 17.8)
        ..close();
      canvas.drawPath(
        ridge,
        Paint()
          ..color = _cutoutColor.withValues(alpha: progress)
          ..style = PaintingStyle.fill,
      );
    }

    if (progress < 0.99) {
      final stroke = Paint()
        ..color = _strokeColor.withValues(alpha: 1.0 - progress * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawRRect(
        frontFrame,
        stroke,
      );
      // Subtle peeking back frame outline
      canvas.drawPath(
        Path()
          ..moveTo(7.4, 6.4)
          ..lineTo(7.4, 4.8)
          ..quadraticBezierTo(7.4, 3.4, 8.8, 3.4)
          ..lineTo(19.0, 3.4)
          ..quadraticBezierTo(20.6, 3.4, 20.6, 5.0)
          ..lineTo(20.6, 14.8)
          ..quadraticBezierTo(20.6, 16.4, 19.0, 16.4)
          ..lineTo(18.6, 16.4),
        stroke,
      );
      canvas.drawCircle(const Offset(8.2, 11.2), 1.35, stroke);
      canvas.drawPath(
        Path()
          ..moveTo(5.4, 18.0)
          ..lineTo(9.8, 13.4)
          ..lineTo(12.4, 15.9)
          ..lineTo(14.4, 14.0)
          ..lineTo(16.8, 18.0),
        stroke,
      );
    }
  }

  /// Sleek notched ribbon bookmark with delicate inner sparkle diamond.
  void _paintSaved(Canvas canvas) {
    final ribbon = Path()
      ..moveTo(6.2, 6.0)
      ..quadraticBezierTo(6.2, 3.6, 8.6, 3.6)
      ..lineTo(15.4, 3.6)
      ..quadraticBezierTo(17.8, 3.6, 17.8, 6.0)
      ..lineTo(17.8, 19.5)
      ..quadraticBezierTo(17.8, 20.6, 16.7, 20.0)
      ..lineTo(12.0, 16.6)
      ..lineTo(7.3, 20.0)
      ..quadraticBezierTo(6.2, 20.6, 6.2, 19.5)
      ..close();

    if (progress > 0.01) {
      canvas.drawPath(
        ribbon,
        Paint()
          ..color = activeColor.withValues(alpha: progress * 0.96)
          ..style = PaintingStyle.fill,
      );
      // Inner sparkle diamond cutout
      final sparkle = Path()
        ..moveTo(12.0, 7.6)
        ..quadraticBezierTo(12.3, 9.7, 14.4, 10.0)
        ..quadraticBezierTo(12.3, 10.3, 12.0, 12.4)
        ..quadraticBezierTo(11.7, 10.3, 9.6, 10.0)
        ..quadraticBezierTo(11.7, 9.7, 12.0, 7.6)
        ..close();
      canvas.drawPath(
        sparkle,
        Paint()
          ..color = _cutoutColor.withValues(alpha: progress)
          ..style = PaintingStyle.fill,
      );
    }

    if (progress < 0.99) {
      canvas.drawPath(
        ribbon,
        Paint()
          ..color = _strokeColor.withValues(alpha: 1.0 - progress * 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.85
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  /// Refined circular portrait emblem with floating head & curved shoulders.
  void _paintProfile(Canvas canvas) {
    const center = Offset(12, 12);
    const outerRadius = 8.9;
    const headCenter = Offset(12, 9.4);
    const headRadius = 2.95;

    final shoulders = Path()
      ..moveTo(6.9, 17.5)
      ..quadraticBezierTo(8.3, 14.0, 12.0, 14.0)
      ..quadraticBezierTo(15.7, 14.0, 17.1, 17.5);

    if (progress > 0.01) {
      canvas.drawCircle(
        center,
        outerRadius,
        Paint()
          ..color = activeColor.withValues(alpha: progress * 0.96)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        headCenter,
        headRadius,
        Paint()
          ..color = _cutoutColor.withValues(alpha: progress)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        Path()
          ..addPath(shoulders, Offset.zero)
          ..arcToPoint(
            const Offset(6.9, 17.5),
            radius: const Radius.circular(8.9),
            clockwise: true,
          )
          ..close(),
        Paint()
          ..color = _cutoutColor.withValues(alpha: progress)
          ..style = PaintingStyle.fill,
      );
    }

    if (progress < 0.99) {
      final stroke = Paint()
        ..color = _strokeColor.withValues(alpha: 1.0 - progress * 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.85
        ..strokeCap = StrokeCap.round;
      canvas.drawCircle(center, outerRadius, stroke);
      canvas.drawCircle(headCenter, headRadius, stroke);
      canvas.drawPath(shoulders, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _PicoraNavIconPainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.inactiveColor != inactiveColor ||
      oldDelegate.isDark != isDark;
}
