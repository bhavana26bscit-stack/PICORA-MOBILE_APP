import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/picora_logo.dart';

/// Flagship animated Picora splash screen featuring a luminous sapphire canvas,
/// rotating geometric aperture rings, choreographed emblem reveal, and smooth
/// fade transition to the login screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onComplete,
    this.duration = const Duration(milliseconds: 2400),
  });

  final VoidCallback onComplete;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introCtrl;
  late final AnimationController _ambientCtrl;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoRotation;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _progress;
  Timer? _exitTimer;
  bool _didComplete = false;

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    );
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);

    _logoOpacity = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _introCtrl,
        curve: const Interval(0.0, 0.54, curve: Curves.easeOutBack),
      ),
    );
    _logoRotation = Tween<double>(begin: -0.34, end: 0.0).animate(
      CurvedAnimation(
        parent: _introCtrl,
        curve: const Interval(0.0, 0.62, curve: Curves.easeOutCubic),
      ),
    );
    _textOpacity = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.32, 0.72, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introCtrl,
        curve: const Interval(0.32, 0.76, curve: Curves.easeOutCubic),
      ),
    );
    _taglineOpacity = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.54, 0.94, curve: Curves.easeOut),
    );
    _progress = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.18, 1.0, curve: Curves.easeInOutCubic),
    );

    _introCtrl.forward();
    _exitTimer = Timer(widget.duration, _finish);
  }

  void _finish() {
    if (_didComplete || !mounted) return;
    _didComplete = true;
    _exitTimer?.cancel();
    widget.onComplete();
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    _introCtrl.dispose();
    _ambientCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _finish,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A245C),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Rich layered sapphire gradient background
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1F63EB),
                    Color(0xFF1344B8),
                    Color(0xFF0A2152),
                    Color(0xFF07132B),
                  ],
                  stops: [0.0, 0.36, 0.74, 1.0],
                ),
              ),
            ),
            // Subtle floating ambient light rings & glow orbs
            AnimatedBuilder(
              animation: _ambientCtrl,
              builder: (context, _) => CustomPaint(
                painter: _SplashBackdropPainter(phase: _ambientCtrl.value),
              ),
            ),
            // Center brand lockup
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    AnimatedBuilder(
                      animation: _introCtrl,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _logoOpacity.value,
                          child: Transform.scale(
                            scale: _logoScale.value,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Soft expanding halo ring
                                Container(
                                  width: 118 + (_logoOpacity.value * 16),
                                  height: 118 + (_logoOpacity.value * 16),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.16 * _logoOpacity.value,
                                      ),
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 102,
                                  height: 102,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.10),
                                  ),
                                ),
                                PicoraLogo(
                                  size: 86,
                                  inverted: true,
                                  rotation: _logoRotation.value,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 26),
                    SlideTransition(
                      position: _textSlide,
                      child: FadeTransition(
                        opacity: _textOpacity,
                        child: Column(
                          children: [
                            const Text(
                              'PICORA',
                              style: TextStyle(
                                fontSize: 38,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.2,
                                color: Colors.white,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                              ),
                              child: const Text(
                                'CULTURE & HERITAGE',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.0,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeTransition(
                      opacity: _taglineOpacity,
                      child: Text(
                        context.tr.tagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.25,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),
                    // Subtle minimal progress bar
                    FadeTransition(
                      opacity: _taglineOpacity,
                      child: Column(
                        children: [
                          SizedBox(
                            width: 116,
                            height: 3.5,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: Stack(
                                children: [
                                  Container(
                                    color: Colors.white.withValues(alpha: 0.18),
                                  ),
                                  AnimatedBuilder(
                                    animation: _progress,
                                    builder: (context, _) => FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: _progress.value.clamp(0.08, 1.0),
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xFF93C5FD),
                                              Colors.white,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            context.tr.tapToContinue,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.6,
                              color: Colors.white.withValues(alpha: 0.44),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashBackdropPainter extends CustomPainter {
  _SplashBackdropPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Top-left luminous sky orb
    final orb1 = Offset(w * 0.18 + phase * 18, h * 0.16 + phase * 10);
    canvas.drawCircle(
      orb1,
      w * 0.56,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.skyAccent.withValues(alpha: 0.30),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: orb1, radius: w * 0.56)),
    );

    // Bottom-right deep cerulean halo
    final orb2 = Offset(w * 0.88 - phase * 14, h * 0.86 - phase * 12);
    canvas.drawCircle(
      orb2,
      w * 0.52,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF3B82F6).withValues(alpha: 0.24),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: orb2, radius: w * 0.52)),
    );

    // Delicate architectural concentric aperture arcs
    final center = Offset(w / 2, h * 0.46);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.white.withValues(alpha: 0.06);

    canvas.drawCircle(center, w * (0.42 + phase * 0.025), ringPaint);
    canvas.drawCircle(center, w * (0.64 - phase * 0.02), ringPaint);
    canvas.drawCircle(center, w * 0.86, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _SplashBackdropPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
