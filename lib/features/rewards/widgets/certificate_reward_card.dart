import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/certificate_model.dart';

/// Compact, sleek, motivating Global Certificate card with individual 3:2
/// certificate artwork, animated progress bar, subtle glow pulse for next
/// unlockable target, and crisp Claim / Points Remaining action pills.
class CertificateRewardCard extends StatefulWidget {
  final GlobalCertificate certificate;
  final int currentPoints;
  final bool isClaimed;
  final bool highlightPulse;
  final VoidCallback onClaimTap;
  final VoidCallback? onDetailsTap;

  const CertificateRewardCard({
    super.key,
    required this.certificate,
    required this.currentPoints,
    required this.isClaimed,
    required this.onClaimTap,
    this.highlightPulse = false,
    this.onDetailsTap,
  });

  @override
  State<CertificateRewardCard> createState() => _CertificateRewardCardState();
}

class _CertificateRewardCardState extends State<CertificateRewardCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.highlightPulse && !widget.isClaimed) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant CertificateRewardCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldPulse = widget.highlightPulse && !widget.isClaimed;
    if (shouldPulse && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!shouldPulse && _pulseController.isAnimating) {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cert = widget.certificate;
    final remaining = cert.remainingPoints(widget.currentPoints);
    final isReady = !widget.isClaimed && cert.isUnlocked(widget.currentPoints);
    final progress =
        widget.isClaimed ? 1.0 : cert.progressFor(widget.currentPoints);

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final glow = widget.highlightPulse && !widget.isClaimed
            ? 0.05 + (_pulseController.value * 0.14)
            : 0.03;
        final borderColor = widget.isClaimed
            ? AppColors.success.withValues(alpha: 0.55)
            : isReady
                ? AppColors.primary
                    .withValues(alpha: 0.40 + (_pulseController.value * 0.40))
                : widget.highlightPulse
                    ? AppColors.amber
                        .withValues(alpha: 0.40 + (_pulseController.value * 0.35))
                    : AppColors.border;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: borderColor,
              width: (isReady || widget.highlightPulse) ? 1.4 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: (isReady
                        ? AppColors.primary
                        : widget.highlightPulse
                            ? AppColors.amber
                            : AppColors.primaryDeep)
                    .withValues(alpha: glow),
                blurRadius: widget.highlightPulse ? 12 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: child,
        );
      },
      child: InkWell(
        onTap: widget.onDetailsTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Compact 3:2 individual certificate thumbnail
              Stack(
                children: [
                  Container(
                    width: 84,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoftBlue,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      cert.imageAsset,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isClaimed || isReady
                            ? AppColors.success
                            : Colors.black.withValues(alpha: 0.62),
                      ),
                      child: Icon(
                        widget.isClaimed || isReady
                            ? Icons.check_rounded
                            : Icons.lock_outline_rounded,
                        size: 11,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            cert.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.8,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: widget.isClaimed || isReady
                                ? AppColors.surfaceSoftGreen
                                : AppColors.goldBadgeBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${cert.requiredPoints} Pts',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: widget.isClaimed || isReady
                                  ? AppColors.successDark
                                  : AppColors.goldBadgeText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 2,
                        children: [
                          Text(
                            '${cert.vendorName} • ${cert.examCode}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            widget.isClaimed
                                ? 'Claimed'
                                : isReady
                                    ? 'Ready!'
                                    : remaining <= 40
                                        ? 'Almost! $remaining left'
                                        : '$remaining pts left',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: widget.isClaimed || isReady
                                  ? AppColors.successDark
                                  : AppColors.orangeAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Expanded(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: progress),
                            duration: const Duration(milliseconds: 650),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: value,
                                  minHeight: 5.5,
                                  backgroundColor: AppColors.chipUnselected,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    widget.isClaimed || isReady
                                        ? AppColors.success
                                        : AppColors.primary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: widget.isClaimed ? null : widget.onClaimTap,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: widget.isClaimed
                                  ? AppColors.surfaceSoftGreen
                                  : isReady
                                      ? AppColors.primary
                                      : AppColors.surfaceSoftBlue,
                              borderRadius: BorderRadius.circular(14),
                              border: widget.isClaimed || isReady
                                  ? null
                                  : Border.all(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.25),
                                    ),
                            ),
                            child: Text(
                              widget.isClaimed
                                  ? 'Claimed'
                                  : isReady
                                      ? 'Claim'
                                      : 'Details',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: widget.isClaimed
                                    ? AppColors.successDark
                                    : isReady
                                        ? Colors.white
                                        : AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
