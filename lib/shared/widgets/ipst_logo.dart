import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Official IPS(T) Academy brand emblem cropped tightly to the [IPST / ACADEMY] mark.
class IpstLogo extends StatelessWidget {
  final bool darkOnLight;
  final double scale;
  final bool compact;

  const IpstLogo({
    super.key,
    this.darkOnLight = false,
    this.scale = 1.0,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48 * scale,
            height: 30 * scale,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.asset(
                'assets/images/ipst_logo.jpg',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Text(
            'IPS(T) Academy',
            style: TextStyle(
              fontSize: 16 * scale,
              fontWeight: FontWeight.w700,
              color: darkOnLight ? AppColors.primaryDeep : Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ],
      );
    }

    return Container(
      width: 176 * scale,
      padding: EdgeInsets.all(6 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: darkOnLight
              ? AppColors.border
              : Colors.white.withValues(alpha: 0.9),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: darkOnLight ? 0.08 : 0.16),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: 571 / 345,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            'assets/images/ipst_logo.jpg',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
