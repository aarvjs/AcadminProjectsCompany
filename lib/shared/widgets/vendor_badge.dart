import 'package:flutter/material.dart';
import '../models/course_model.dart';

/// Clean vector-styled vendor badge matching the certification cards
/// in My Courses, Redeem Points, and the Program Info poster.
class VendorBadge extends StatelessWidget {
  final VendorType vendor;
  final double width;
  final double height;

  const VendorBadge({
    super.key,
    required this.vendor,
    this.width = 92,
    this.height = 58,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Center(child: _buildBadgeContent()),
    );
  }

  Widget _buildBadgeContent() {
    switch (vendor) {
      case VendorType.cisco:
      case VendorType.ccnp:
        return _CiscoBadge(
          label: vendor == VendorType.ccnp ? 'CCNP' : 'CISCO',
          accentColor: vendor == VendorType.ccnp
              ? const Color(0xFF6B21A8)
              : const Color(0xFF049FD9),
        );
      case VendorType.meraki:
        return const _CiscoBadge(
          label: 'Meraki',
          accentColor: Color(0xFF15803D),
        );
      case VendorType.comptiaLinux:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'CompTIA',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFFDC2626),
                height: 1.1,
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFDC2626), width: 1.2),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                'Linux+',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                  height: 1.1,
                ),
              ),
            ),
          ],
        );
      case VendorType.aws:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'aws',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E293B),
                letterSpacing: -0.5,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 2),
            CustomPaint(
              size: const Size(44, 9),
              painter: _AwsSmilePainter(),
            ),
          ],
        );
      case VendorType.paloAlto:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.shield_rounded,
                size: 12,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 5),
            const Flexible(
              child: Text(
                'paloalto',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ],
        );
    }
  }
}

class _CiscoBadge extends StatelessWidget {
  final String label;
  final Color accentColor;

  const _CiscoBadge({
    required this.label,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(52, 20),
          painter: _CiscoBridgePainter(color: const Color(0xFF049FD9)),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: accentColor,
            letterSpacing: 1.1,
            height: 1.0,
          ),
        ),
      ],
    );
  }
}

/// Draws Cisco's iconic 9-bar Golden Gate bridge wave silhouette with tapered
/// vertical strokes and crisp rounded caps.
class _CiscoBridgePainter extends CustomPainter {
  final Color color;

  const _CiscoBridgePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.1
      ..strokeCap = StrokeCap.round;

    const relativeTops = [0.62, 0.38, 0.06, 0.36, 0.52, 0.36, 0.06, 0.38, 0.62];
    const relativeBottoms = [0.88, 0.88, 1.0, 0.88, 0.88, 0.88, 1.0, 0.88, 0.88];

    final step = size.width / (relativeTops.length - 1);
    for (int i = 0; i < relativeTops.length; i++) {
      final x = 2 + (step - 0.5) * i;
      final topY = size.height * relativeTops[i];
      final bottomY = size.height * relativeBottoms[i];
      canvas.drawLine(Offset(x, topY), Offset(x, bottomY), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CiscoBridgePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _AwsSmilePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(2, 2)
      ..quadraticBezierTo(size.width * 0.5, size.height + 2, size.width - 4, 2);

    canvas.drawPath(path, paint);

    // Arrowhead
    final arrowPaint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width - 7, 1),
      Offset(size.width - 2, 2),
      arrowPaint,
    );
    canvas.drawLine(
      Offset(size.width - 4, 6),
      Offset(size.width - 2, 2),
      arrowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
