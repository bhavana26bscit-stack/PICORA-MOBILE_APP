import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Smooth staggered entrance animation using opacity + gentle vertical drift.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 360),
    this.offsetY = 14,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    final totalMs = delay.inMilliseconds + duration.inMilliseconds;
    final startInterval = totalMs == 0 ? 0.0 : delay.inMilliseconds / totalMs;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(
        startInterval.clamp(0.0, 0.90),
        1.0,
        curve: Curves.easeOutCubic,
      ),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * offsetY),
          child: child,
        ),
      ),
    );
  }
}

/// Tactile press-down scale wrapper for cards, tiles, and interactive buttons.
/// Uses lightweight compositor transforms (scale + subtle opacity) with optional
/// desktop/web hover lift and light haptic feedback.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.scaleFactor = 0.975,
    this.enableHover = true,
    this.enableHaptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scaleFactor;
  final bool enableHover;
  final bool enableHaptic;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;
  bool _hovered = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final double targetScale;
    if (_pressed && _enabled) {
      targetScale = widget.scaleFactor;
    } else if (_hovered && widget.enableHover && _enabled) {
      targetScale = 1.012;
    } else {
      targetScale = 1.0;
    }

    final duration = _pressed
        ? const Duration(milliseconds: 95)
        : const Duration(milliseconds: 180);

    final content = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.enableHaptic) HapticFeedback.lightImpact();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: targetScale,
        duration: duration,
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: (_pressed && _enabled) ? 0.96 : 1.0,
          duration: duration,
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );

    if (!widget.enableHover || !_enabled) return content;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: content,
    );
  }
}

/// Lightweight pop transition for favorite, bookmark, and state toggle icons.
class PicoraAnimatedIconToggle extends StatelessWidget {
  const PicoraAnimatedIconToggle({
    super.key,
    required this.active,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.activeColor,
    required this.inactiveColor,
    this.size = 16,
  });

  final bool active;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final Color activeColor;
  final Color inactiveColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.72, end: 1.0).animate(anim),
          child: child,
        ),
      ),
      child: Icon(
        active ? activeIcon : inactiveIcon,
        key: ValueKey(active),
        size: size,
        color: active ? activeColor : inactiveColor,
      ),
    );
  }
}

/// Subtle, lightweight shimmering placeholder tailored to Picora's blue/white
/// light and midnight-sapphire dark palettes. Supports either a continuous
/// [loop] (for short-lived async spinners) or a single smooth sweep that rests
/// gently at the tinted base color (keeping offscreen/slow images battery-friendly).
class PicoraShimmerBox extends StatefulWidget {
  const PicoraShimmerBox({
    super.key,
    this.borderRadius,
    this.width,
    this.height,
    this.loop = true,
  });

  final BorderRadius? borderRadius;
  final double? width;
  final double? height;
  final bool loop;

  @override
  State<PicoraShimmerBox> createState() => _PicoraShimmerBoxState();
}

class _PicoraShimmerBoxState extends State<PicoraShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  @override
  void initState() {
    super.initState();
    if (widget.loop) {
      _controller.repeat();
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final base = isDark ? const Color(0xFF132036) : const Color(0xFFEDF2F9);
    final highlight =
        isDark ? const Color(0xFF1D3050) : const Color(0xFFF8FAFE);

    final box = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final shift = (_controller.value * 2.4) - 1.2;
          return SizedBox(
            width: widget.width,
            height: widget.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: base,
                gradient: LinearGradient(
                  begin: Alignment(shift - 0.6, -0.15),
                  end: Alignment(shift + 0.6, 0.15),
                  colors: [base, highlight, base],
                  stops: const [0.1, 0.5, 0.9],
                ),
              ),
            ),
          );
        },
      ),
    );

    if (widget.borderRadius != null) {
      return ClipRRect(borderRadius: widget.borderRadius!, child: box);
    }
    return box;
  }
}

/// Subtle 3-dot breathing loading indicator for buttons and inline async states.
class PicoraLoadingPulse extends StatefulWidget {
  const PicoraLoadingPulse({
    super.key,
    this.color,
    this.dotSize = 6.5,
  });

  final Color? color;
  final double dotSize;

  @override
  State<PicoraLoadingPulse> createState() => _PicoraLoadingPulseState();
}

class _PicoraLoadingPulseState extends State<PicoraLoadingPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 960),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dotColor = widget.color ?? context.accentColor;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final phase = (_controller.value - i * 0.18) % 1.0;
              final wave =
                  phase < 0.5 ? (phase * 2.0) : (1.0 - (phase - 0.5) * 2.0);
              final scale = 0.72 + wave * 0.34;
              final opacity = 0.38 + wave * 0.62;
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: widget.dotSize * 0.32),
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: widget.dotSize,
                      height: widget.dotSize,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
