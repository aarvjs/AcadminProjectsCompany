import 'dart:math' as math;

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

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _bounceController;
  int _currentPage = 0;

  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      title: 'Unlock Global IT\nCertifications\nwith IPST Academy',
      subtitle:
          'Collect reward points as you learn and unlock prestigious global certificates.',
      illustrationType: _IllustrationType.certificateOrbit,
    ),
    _OnboardingSlideData(
      title: 'Earn Reward Points\nThrough Referrals\n& Performance',
      subtitle:
          'Get 20 points per referral admission plus attendance and semester evaluation bonuses.',
      illustrationType: _IllustrationType.referralStudent,
    ),
    _OnboardingSlideData(
      title: 'Claim Cisco, AWS,\nMicrosoft & Linux+\nCertificates',
      subtitle:
          'Track your reward points balance and claim Global IT Certifications effortlessly.',
      illustrationType: _IllustrationType.achievementStudent,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounceController.dispose();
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
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _goToLogin,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(52, 34),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const IpstLogo(scale: 0.94),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppStrings.onboardingPillars,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.92),
                      letterSpacing: 0.4,
                    ),
                  ),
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
                    return _OnboardingSlide(
                      data: _slides[index],
                      bounceAnimation: _bounceController,
                    );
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
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 22),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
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
                            fontSize: 16.5,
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

enum _IllustrationType {
  certificateOrbit,
  referralStudent,
  achievementStudent,
}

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
  final Animation<double> bounceAnimation;

  const _OnboardingSlide({
    required this.data,
    required this.bounceAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 370;
        final illustrationSize = compact ? 154.0 : 206.0;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 16).clamp(0.0, 1000.0),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: _SlideIllustration(
                    type: data.illustrationType,
                    size: illustrationSize,
                    bounceAnimation: bounceAnimation,
                  ),
                ),
                SizedBox(height: compact ? 14 : 20),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: compact ? 21 : 25.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.18,
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    data.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: compact ? 13 : 14.5,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.90),
                      height: 1.42,
                    ),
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
  final Animation<double> bounceAnimation;

  static const List<String> _orbitCertificates = [
    'assets/images/cert_ccna.jpg',
    'assets/images/cert_aws.jpg',
    'assets/images/cert_az104.jpg',
    'assets/images/cert_palo.jpg',
    'assets/images/cert_linux.jpg',
  ];

  const _SlideIllustration({
    required this.type,
    required this.size,
    required this.bounceAnimation,
  });

  @override
  Widget build(BuildContext context) {
    if (type == _IllustrationType.certificateOrbit) {
      final badgeSize = size * 0.27;
      final centerSize = size * 0.34;
      final orbitRadius = size * 0.355;

      return SizedBox(
        width: size,
        height: size,
        child: AnimatedBuilder(
          animation: bounceAnimation,
          builder: (context, _) {
            final t = bounceAnimation.value;
            final centerPulse = 1.0 + math.sin(t * math.pi) * 0.045;

            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: orbitRadius * 2,
                  height: orbitRadius * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.45),
                      width: 1.6,
                    ),
                  ),
                ),
                Container(
                  width: size * 0.96,
                  height: size * 0.96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                      width: 1,
                    ),
                  ),
                ),
                Transform.scale(
                  scale: centerPulse,
                  child: Container(
                    width: centerSize,
                    height: centerSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFD86B), AppColors.gold],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold.withValues(alpha: 0.38),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      size: centerSize * 0.54,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                ),
                for (int i = 0; i < _orbitCertificates.length; i++)
                  _buildOrbitCertificate(
                    assetPath: _orbitCertificates[i],
                    index: i,
                    total: _orbitCertificates.length,
                    radius: orbitRadius,
                    badgeSize: badgeSize,
                    animValue: t,
                  ),
              ],
            );
          },
        ),
      );
    }

    final imageAsset = type == _IllustrationType.referralStudent
        ? 'assets/images/promo_refer_earn.jpg'
        : 'assets/images/promo_global_certs.jpg';

    return AnimatedBuilder(
      animation: bounceAnimation,
      builder: (context, child) {
        final offsetY = math.sin(bounceAnimation.value * math.pi) * -6.0;
        return Transform.translate(
          offset: Offset(0, offsetY),
          child: child,
        );
      },
      child: Container(
        width: size * 0.90,
        height: size * 0.90,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(
            color: AppColors.gold,
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            imageAsset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
      ),
    );
  }

  Widget _buildOrbitCertificate({
    required String assetPath,
    required int index,
    required int total,
    required double radius,
    required double badgeSize,
    required double animValue,
  }) {
    final angle = -math.pi / 2 + (2 * math.pi * index / total);
    final phase = index * 0.72;
    final bounceY = math.sin((animValue * math.pi * 2) + phase) * 5.0;
    final scale = 0.96 + (0.08 * ((math.sin((animValue * math.pi * 2) + phase) + 1) / 2));

    final dx = math.cos(angle) * radius;
    final dy = math.sin(angle) * radius + bounceY;

    return Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: badgeSize,
          height: badgeSize,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(
              color: AppColors.gold,
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              assetPath,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
