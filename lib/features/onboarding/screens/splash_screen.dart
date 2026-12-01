import 'dart:async';

import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/ipst_logo.dart';
import 'onboarding_screen.dart';

/// Theme-matched royal-blue splash screen with crisp vector crest artwork,
/// brand wordmark, and smooth transition into OnboardingScreen.
class SplashScreen extends StatefulWidget {
  final Duration duration;

  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 1800),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );

    _animController.forward();
    _timer = Timer(widget.duration, _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const OnboardingScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0052BA),
              Color(0xFF003B91),
              Color(0xFF002159),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Crisp scalable vector backdrop geometry
            Positioned.fill(
              child: CustomPaint(
                painter: _SplashVectorBackdropPainter(),
              ),
            ),
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Crisp SVG-style vector shield & graduation emblem
                            SizedBox(
                              width: 112,
                              height: 112,
                              child: CustomPaint(
                                painter: _AcademyCrestVectorPainter(),
                              ),
                            ),
                            const SizedBox(height: 18),
                            const IpstLogo(scale: 1.08),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: AppColors.gold.withValues(alpha: 0.55),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                AppStrings.tagline,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.gold,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          Text(
                            AppStrings.onboardingPillars,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.85),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: 120,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                minHeight: 3.5,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.gold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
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

/// Minimal geometric vector rings & curved arcs in the background.
class _SplashVectorBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.14),
      size.width * 0.34,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.14),
      size.width * 0.48,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.84),
      size.width * 0.38,
      ringPaint,
    );

    final wavePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;

    final wavePath = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.72,
        size.width,
        size.height * 0.84,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(wavePath, wavePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Crisp vector shield + graduation cap + network node crest.
class _AcademyCrestVectorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Outer translucent halo circle
    final haloPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, h / 2), w * 0.47, haloPaint);

    final ringPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawCircle(Offset(cx, h / 2), w * 0.47, ringPaint);

    // Shield vector path
    final shieldPath = Path()
      ..moveTo(cx, h * 0.17)
      ..lineTo(w * 0.78, h * 0.27)
      ..lineTo(w * 0.75, h * 0.57)
      ..quadraticBezierTo(cx, h * 0.84, cx, h * 0.84)
      ..quadraticBezierTo(cx, h * 0.84, w * 0.25, h * 0.57)
      ..lineTo(w * 0.22, h * 0.27)
      ..close();

    final shieldFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1565C0), Color(0xFF002B70)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(shieldPath, shieldFill);

    final shieldStroke = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawPath(shieldPath, shieldStroke);

    // Graduation mortarboard diamond inside shield
    final capPath = Path()
      ..moveTo(cx, h * 0.34)
      ..lineTo(w * 0.68, h * 0.44)
      ..lineTo(cx, h * 0.54)
      ..lineTo(w * 0.32, h * 0.44)
      ..close();

    final capPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(capPath, capPaint);

    // Cap base
    final basePath = Path()
      ..moveTo(w * 0.39, h * 0.50)
      ..lineTo(w * 0.39, h * 0.60)
      ..quadraticBezierTo(cx, h * 0.66, w * 0.61, h * 0.60)
      ..lineTo(w * 0.61, h * 0.50)
      ..quadraticBezierTo(cx, h * 0.56, w * 0.39, h * 0.50)
      ..close();
    canvas.drawPath(basePath, capPaint);

    // Gold tassel on right side of cap
    final tasselPaint = Paint()
      ..color = AppColors.gold
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.65, h * 0.45),
      Offset(w * 0.65, h * 0.61),
      tasselPaint,
    );
    canvas.drawCircle(
      Offset(w * 0.65, h * 0.625),
      2.6,
      Paint()..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
