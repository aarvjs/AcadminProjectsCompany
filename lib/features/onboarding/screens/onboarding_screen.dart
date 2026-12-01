import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/ipst_logo.dart';
import '../../authentication/screens/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      title: 'Build Your\nIT Career with\nIPST Academy',
      subtitle: 'Learn, Practice, Get Certified\nand Earn Reward Points.',
      illustrationType: _IllustrationType.graduationBooks,
    ),
    _OnboardingSlideData(
      title: 'Refer Friends &\nEarn 20 Points\nPer Admission',
      subtitle:
          'Invite peers to 2 or 3 Year Programs and\naccumulate points automatically.',
      illustrationType: _IllustrationType.referralGift,
    ),
    _OnboardingSlideData(
      title: 'Redeem Points for\nGlobal Tech\nCertifications',
      subtitle:
          'Unlock CCNA, Linux+, AWS Cloud, Palo Alto,\nMeraki & CCNP certification vouchers.',
      illustrationType: _IllustrationType.trophyCert,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _onPrimaryAction() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0052BA),
              Color(0xFF003B91),
              Color(0xFF002463),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 48),
                    const Spacer(),
                    TextButton(
                      onPressed: _goToLogin,
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const IpstLogo(scale: 1.0),
              const SizedBox(height: 12),
              Text(
                AppStrings.onboardingPillars,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.92),
                  letterSpacing: 0.4,
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    return _OnboardingSlide(data: _slides[index]);
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 10 : 8,
                    height: active ? 10 : 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.38),
                    ),
                  );
                }),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _onPrimaryAction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryDeep,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _currentPage == _slides.length - 1
                              ? 'Get Started'
                              : 'Next',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: AppColors.primaryDeep,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _IllustrationType { graduationBooks, referralGift, trophyCert }

class _OnboardingSlideData {
  final String title;
  final String subtitle;
  final _IllustrationType illustrationType;

  const _OnboardingSlideData({
    required this.title,
    required this.subtitle,
    required this.illustrationType,
  });
}

class _OnboardingSlide extends StatelessWidget {
  final _OnboardingSlideData data;

  const _OnboardingSlide({required this.data});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 420;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: _SlideIllustration(
                    type: data.illustrationType,
                    size: compact ? 120 : 156,
                  ),
                ),
                SizedBox(height: compact ? 18 : 28),
                Text(
                  data.title,
                  style: TextStyle(
                    fontSize: compact ? 24 : 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.18,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  data.subtitle,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SlideIllustration extends StatelessWidget {
  final _IllustrationType type;
  final double size;

  const _SlideIllustration({
    required this.type,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    if (type == _IllustrationType.graduationBooks) {
      return SizedBox(
        width: size * 1.25,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft outer halo
            Container(
              width: size * 0.92,
              height: size * 0.92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            // Bottom orange book
            Positioned(
              bottom: size * 0.1,
              child: Container(
                width: size * 0.82,
                height: size * 0.17,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: Align(
                  alignment: Alignment.center,
                  child: Container(
                    height: size * 0.07,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            // Middle blue book
            Positioned(
              bottom: size * 0.25,
              child: Container(
                width: size * 0.78,
                height: size * 0.17,
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                ),
                child: Align(
                  alignment: Alignment.center,
                  child: Container(
                    height: size * 0.07,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            // Graduation cap on top
            Positioned(
              top: size * 0.06,
              child: Icon(
                Icons.school_rounded,
                size: size * 0.54,
                color: const Color(0xFF1E293B),
                shadows: [
                  Shadow(
                    color: Colors.white.withValues(alpha: 0.25),
                    blurRadius: 14,
                  ),
                ],
              ),
            ),
            // Gold tassel accent
            Positioned(
              top: size * 0.24,
              right: size * 0.22,
              child: Container(
                width: 6,
                height: size * 0.26,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final IconData mainIcon = type == _IllustrationType.referralGift
        ? Icons.card_giftcard_rounded
        : Icons.emoji_events_rounded;

    return Container(
      width: size * 0.88,
      height: size * 0.88,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1.5,
        ),
      ),
      child: Icon(
        mainIcon,
        size: size * 0.48,
        color: AppColors.gold,
      ),
    );
  }
}
