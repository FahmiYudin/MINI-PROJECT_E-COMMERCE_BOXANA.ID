import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';

// ============================================================
// ONBOARDING PAGE
// 3-slide onboarding with illustrations and page indicator
// ============================================================

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _currentPage = 0;

  static const _slides = [
    _OnboardingSlide(
      emoji: '✨',
      title: 'Dekorasi Kamarmu\ndengan Cahaya Anime',
      subtitle:
          'Lightbox Anime 3D premium dengan efek LED yang memukau. Hadirkan karakter favoritmu ke dalam kamar.',
      color: Color(0xFF1A1A2E),
      accentColor: AppColors.gold,
    ),
    _OnboardingSlide(
      emoji: '🎨',
      title: 'Handmade\nPaper Art 3D',
      subtitle:
          'Setiap lightbox dibuat dengan tangan menggunakan teknik paper art berlapis untuk menghasilkan efek 3D yang nyata.',
      color: Color(0xFF16213E),
      accentColor: Color(0xFF4FC3F7),
    ),
    _OnboardingSlide(
      emoji: '🎁',
      title: 'Hadiah Terbaik\nuntuk Para Wibu',
      subtitle:
          'Cocok untuk kolektor, pecinta anime, dan dekorasi rumah. Custom design tersedia untuk pesanan spesial.',
      color: Color(0xFF0F3460),
      accentColor: AppColors.goldLight,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _goToLogin();
    }
  }

  void _goToLogin() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        children: [
          // ── Page View
          PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (_, i) => _OnboardingSlideWidget(slide: _slides[i]),
          ),

          // ── Skip button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            right: 20,
            child: TextButton(
              onPressed: _goToLogin,
              child: const Text(
                'Lewati',
                style: TextStyle(
                  color: AppColors.lightGray,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // ── Bottom Controls
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 40,
            left: 24,
            right: 24,
            child: Column(
              children: [
                // Page Indicator
                SmoothPageIndicator(
                  controller: _controller,
                  count: _slides.length,
                  effect: ExpandingDotsEffect(
                    activeDotColor: AppColors.gold,
                    dotColor: AppColors.lightGray.withOpacity(0.4),
                    dotHeight: 8,
                    dotWidth: 8,
                    expansionFactor: 4,
                  ),
                ),
                const SizedBox(height: 32),

                // Next / Start Button
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _currentPage == _slides.length - 1
                      ? GoldButton(
                          key: const ValueKey('start'),
                          label: 'Mulai Belanja',
                          icon: Icons.shopping_bag_outlined,
                          onPressed: _goToLogin,
                        )
                      : OutlinedDarkButton(
                          key: const ValueKey('next'),
                          label: 'Selanjutnya',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: _nextPage,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data model for each slide
class _OnboardingSlide {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final Color accentColor;

  const _OnboardingSlide({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.accentColor,
  });
}

// ── Individual slide widget
class _OnboardingSlideWidget extends StatelessWidget {
  final _OnboardingSlide slide;

  const _OnboardingSlideWidget({required this.slide});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [slide.color, AppColors.black],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(),

              // ── Illustration (emoji-based for now, replace with Lottie)
              Container(
                width: size.width * 0.65,
                height: size.width * 0.65,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: slide.accentColor.withOpacity(0.1),
                  border: Border.all(
                    color: slide.accentColor.withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: slide.accentColor.withOpacity(0.2),
                      blurRadius: 60,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    slide.emoji,
                    style: TextStyle(fontSize: size.width * 0.25),
                  ),
                ),
              )
                  .animate()
                  .scale(duration: 500.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 400.ms),

              const Spacer(),

              // ── Title
              Text(
                slide.title,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 500.ms)
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 16),

              // ── Subtitle
              Text(
                slide.subtitle,
                style: const TextStyle(
                  color: AppColors.lightGray,
                  fontSize: 15,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(delay: 350.ms, duration: 500.ms)
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }
}
