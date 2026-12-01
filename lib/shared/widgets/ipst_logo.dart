import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Brand logo matching the IPST Academy mobile UI screenshots:
/// graduation cap icon resting above bold italic "IPST" and "Academy".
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
    final primaryColor = darkOnLight ? AppColors.primaryDeep : Colors.white;
    final subColor = darkOnLight ? AppColors.textPrimary : Colors.white;

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 6),
                child: Text(
                  'IPST',
                  style: TextStyle(
                    fontSize: 22 * scale,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.0,
                    color: primaryColor,
                    height: 1.0,
                  ),
                ),
              ),
              Positioned(
                top: -3 * scale,
                left: -2 * scale,
                child: Transform.rotate(
                  angle: -0.15,
                  child: Icon(
                    Icons.school_rounded,
                    size: 16 * scale,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              'Academy',
              style: TextStyle(
                fontSize: 16 * scale,
                fontWeight: FontWeight.w500,
                color: subColor.withValues(alpha: 0.95),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 10 * scale, left: 10 * scale),
              child: Text(
                'IPST',
                style: TextStyle(
                  fontSize: 40 * scale,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 1.5,
                  color: primaryColor,
                  height: 0.95,
                ),
              ),
            ),
            Positioned(
              top: -2 * scale,
              left: 0,
              child: Transform.rotate(
                angle: -0.18,
                child: Icon(
                  Icons.school_rounded,
                  size: 26 * scale,
                  color: primaryColor,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 2 * scale),
        Text(
          'Academy',
          style: TextStyle(
            fontSize: 22 * scale,
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.italic,
            color: subColor,
            letterSpacing: 0.4,
            height: 1.05,
          ),
        ),
      ],
    );
  }
}
