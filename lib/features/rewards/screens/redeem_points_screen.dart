import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/reward_models.dart';
import '../../../shared/widgets/curved_header.dart';
import '../widgets/redeem_course_card.dart';

class RedeemPointsScreen extends StatelessWidget {
  const RedeemPointsScreen({super.key});

  void _handleRedeemTap(
    BuildContext context,
    RedeemableCertification cert,
    int availablePoints,
  ) {
    final hasEnough = availablePoints >= cert.requiredPoints;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        if (!hasEnough) {
          final needed = cert.requiredPoints - availablePoints;
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Insufficient Points'),
            content: Text(
              'You currently have $availablePoints points. Earn $needed more points through referrals or academic performance to redeem ${cert.title}.',
              style: AppTextStyles.bodyLarge,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        }

        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Redeem ${cert.title}?'),
          content: Text(
            'Submit a redemption request for ${cert.title} (${cert.requiredPoints} Points)? Your academy coordinator will review and issue your certification voucher.',
            style: AppTextStyles.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Redemption request submitted for ${cert.title} (${cert.requiredPoints} Points).',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(110, 42),
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final availablePoints = AppData.currentStudent.availablePoints;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const CurvedHeader(title: 'Redeem Points'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 24),
                children: [
                  const Text(
                    'Use your reward points to get\nfree certification courses.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoftBlue,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFD5E4FA)),
                      ),
                      child: Text(
                        'Available Balance: $availablePoints Points',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...AppData.redeemableCertifications.map(
                    (cert) => RedeemCourseCard(
                      certification: cert,
                      availablePoints: availablePoints,
                      onRedeem: () => _handleRedeemTap(
                        context,
                        cert,
                        availablePoints,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
