import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Swipeable promo card matching the "Refer a Friend & Earn 20 Points" hero
/// banner on the Home Dashboard reference screen.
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
        icon: Icons.card_giftcard_rounded,
        onTap: widget.onReferNow,
      ),
      _PromoBannerSlide(
        headlinePrefix: 'Redeem Points for\n',
        headlineHighlight: 'Certifications',
        subtitle: 'Unlock CCNA, AWS Cloud,\nLinux+ and more.',
        ctaLabel: 'Redeem Now',
        icon: Icons.workspace_premium_rounded,
        onTap: widget.onRedeemNow,
      ),
      _PromoBannerSlide(
        headlinePrefix: 'Academic & Test\n',
        headlineHighlight: 'Bonus Points',
        subtitle: 'Score 80%+ in tests or 90%+\nattendance to earn more.',
        ctaLabel: 'View Rules',
        icon: Icons.emoji_events_rounded,
        onTap: widget.onProgramRules,
      ),
    ];

    return Container(
      height: 204,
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
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(slides.length, (index) {
                final active = index == _activePage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 8 : 6.5,
                  height: active ? 8 : 6.5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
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
    );
  }
}

class _PromoBannerSlide extends StatelessWidget {
  final String headlinePrefix;
  final String headlineHighlight;
  final String subtitle;
  final String ctaLabel;
  final IconData icon;
  final VoidCallback onTap;

  const _PromoBannerSlide({
    required this.headlinePrefix,
    required this.headlineHighlight,
    required this.subtitle,
    required this.ctaLabel,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 24),
      child: Row(
        children: [
          Expanded(
            flex: 3,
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
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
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
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.9),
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
                                fontSize: 13.5,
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
          const SizedBox(width: 10),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            child: Icon(
              icon,
              size: 44,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}
