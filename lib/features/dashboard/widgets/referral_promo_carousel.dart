import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Swipeable promo card on the Home Dashboard featuring a full-height
/// right-half Indian student visual blended cleanly into the royal-blue hero card.
class ReferralPromoCarousel extends StatefulWidget {
  final VoidCallback onReferNow;
  final VoidCallback onRedeemNow;
  final VoidCallback onProgramRules;

  const ReferralPromoCarousel({
    super.key,
    required this.onReferNow,
    required this.onRedeemNow,
    required this.onProgramRules,
  });

  @override
  State<ReferralPromoCarousel> createState() => _ReferralPromoCarouselState();
}

class _ReferralPromoCarouselState extends State<ReferralPromoCarousel> {
  final PageController _controller = PageController();
  int _activePage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = [
      _PromoBannerSlide(
        headlinePrefix: 'Refer a Friend &\nEarn ',
        headlineHighlight: '20 Points',
        subtitle: 'Help your friends join IPST\nand get rewarded!',
        ctaLabel: 'Refer Now',
        imageAsset: 'assets/images/promo_refer_earn.jpg',
        fallbackIcon: Icons.card_giftcard_rounded,
        onTap: widget.onReferNow,
      ),
      _PromoBannerSlide(
        headlinePrefix: 'Unlock Global\n',
        headlineHighlight: 'Certifications',
        subtitle: 'Claim CCNA, AWS Cloud,\nLinux+, Microsoft & more.',
        ctaLabel: 'Claim Certs',
        imageAsset: 'assets/images/promo_global_certs.jpg',
        fallbackIcon: Icons.workspace_premium_rounded,
        onTap: widget.onRedeemNow,
      ),
      _PromoBannerSlide(
        headlinePrefix: 'Academic & Test\n',
        headlineHighlight: 'Bonus Points',
        subtitle: 'Score 80%+ in tests or 90%+\nattendance to earn more.',
        ctaLabel: 'View Rules',
        imageAsset: 'assets/images/promo_academic_bonus.jpg',
        fallbackIcon: Icons.emoji_events_rounded,
        onTap: widget.onProgramRules,
      ),
    ];

    return Container(
      height: 210,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: slides.length,
              onPageChanged: (index) => setState(() => _activePage = index),
              itemBuilder: (_, index) => slides[index],
            ),
            Positioned(
              bottom: 10,
              left: 16,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(slides.length, (index) {
                  final active = index == _activePage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 6),
                    width: active ? 18 : 7,
                    height: 6.5,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: active
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.45),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoBannerSlide extends StatelessWidget {
  final String headlinePrefix;
  final String headlineHighlight;
  final String subtitle;
  final String ctaLabel;
  final String imageAsset;
  final IconData fallbackIcon;
  final VoidCallback onTap;

  const _PromoBannerSlide({
    required this.headlinePrefix,
    required this.headlineHighlight,
    required this.subtitle,
    required this.ctaLabel,
    required this.imageAsset,
    required this.fallbackIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final rightHalfWidth = totalWidth * 0.54;
        final leftContentWidth = totalWidth * 0.56;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Full-height right-half Indian student visual
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: rightHalfWidth,
              child: Image.asset(
                imageAsset,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, _, _) => Container(
                  color: Colors.white.withValues(alpha: 0.08),
                  child: Center(
                    child: Icon(
                      fallbackIcon,
                      size: 56,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              ),
            ),
            // Soft left-side royal-blue blend so text & image transition seamlessly
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      const Color(0xFF0A4DBA),
                      const Color(0xFF0A4DBA),
                      const Color(0xFF0A4DBA).withValues(alpha: 0.85),
                      const Color(0xFF0A4DBA).withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.42, 0.54, 0.72],
                  ),
                ),
              ),
            ),
            // Left half text and CTA
            Positioned(
              top: 0,
              bottom: 22,
              left: 0,
              width: leftContentWidth,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RichText(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.18,
                          ),
                          children: [
                            TextSpan(text: headlinePrefix),
                            TextSpan(
                              text: headlineHighlight,
                              style: const TextStyle(color: AppColors.gold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: onTap,
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  ctaLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: AppColors.textPrimary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
