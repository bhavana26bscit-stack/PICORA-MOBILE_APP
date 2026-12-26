import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Polished 3-slide editorial onboarding shown on first launch (and replayable from Profile).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    _SlideData(
      eyebrow: 'DISCOVER',
      title: 'Explore living culture\nand ancient heritage',
      body:
          'Browse classical dance, music, festivals, textiles, paintings, sculptures, handicrafts, and monuments.',
      image: 'assets/images/culture_brihadeeswarar.jpg',
    ),
    _SlideData(
      eyebrow: 'LEARN',
      title: 'Authentic stories behind\nevery heritage plate',
      body:
          'Read detailed historical backgrounds, origins, traditions, and cultural significance for every photograph.',
      image: 'assets/images/culture_bharatanatyam.jpg',
    ),
    _SlideData(
      eyebrow: 'PRESERVE',
      title: 'Bookmark and study\noffline in 3 languages',
      body:
          'Save favorite cultural works and switch effortlessly between English, Tamil, and Hindi anytime.',
      image: 'assets/images/culture_nataraja.jpg',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;
    return Scaffold(
      backgroundColor: AppColors.darkCanvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(slide.image, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.navyShadow.withValues(alpha: 0.42),
                          AppColors.navyShadow.withValues(alpha: 0.14),
                          AppColors.navyShadow.withValues(alpha: 0.78),
                          AppColors.darkCanvas,
                        ],
                        stops: const [0.0, 0.32, 0.72, 1.0],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const _BrandMark(),
                      const SizedBox(width: 10),
                      const Text(
                        'picora',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: widget.onFinished,
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: Column(
                      key: ValueKey(_page),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _slides[_page].eyebrow,
                          style: const TextStyle(
                            color: Color(0xFF7CB2FF),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.8,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _slides[_page].title,
                          style: AppTypography.editorialDisplay(Colors.white)
                              .copyWith(fontSize: 34),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _slides[_page].body,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Row(
                        children: List.generate(_slides.length, (i) {
                          final active = i == _page;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            margin: const EdgeInsets.only(right: 6),
                            width: active ? 24 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.royalBlueLight
                                  : Colors.white.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _next,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.royalBlueDeep,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 15,
                          ),
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: Icon(
                          isLast
                              ? Icons.arrow_forward_rounded
                              : Icons.chevron_right_rounded,
                          size: 20,
                        ),
                        label: Text(isLast ? 'Enter Picora' : 'Continue'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.image,
  });

  final String eyebrow;
  final String title;
  final String body;
  final String image;
}
