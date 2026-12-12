import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/constants/certificate_catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/models/certificate_model.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../courses/screens/course_detail_screen.dart';
import '../widgets/certificate_reward_card.dart';

/// Dedicated Global Certificates claiming screen backed by the provided
/// official certificate image and static certificate tiers (UI-only).
class RedeemPointsScreen extends StatefulWidget {
  const RedeemPointsScreen({super.key});

  @override
  State<RedeemPointsScreen> createState() => _RedeemPointsScreenState();
}

class _RedeemPointsScreenState extends State<RedeemPointsScreen> {
  final Set<String> _claimedIds = <String>{};

  void _handleClaimTap(GlobalCertificate cert, int availablePoints) {
    if (_claimedIds.contains(cert.id)) return;
    final remaining = cert.remainingPoints(availablePoints);

    if (remaining > 0) {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Insufficient Points'),
          content: Text(
            'You currently have $availablePoints points. Collect $remaining more points to unlock ${cert.name} (${cert.requiredPoints} Points).',
            style: AppTextStyles.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Claim ${cert.name}?'),
        content: Text(
          'Your reward balance ($availablePoints Points) is eligible for ${cert.name} (${cert.requiredPoints} Points). Confirm to mark this certificate as claimed.',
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
              setState(() => _claimedIds.add(cert.id));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${cert.name} marked as Claimed!'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(110, 42),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = StudentRepository.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final useLive = repo.isFirebaseReady && repo.isSignedIn;
            final availablePoints = useLive
                ? repo.wallet.availablePoints
                : AppData.currentStudent.availablePoints;
            final nextTarget = CertificateCatalog.nextTargetFor(
              availablePoints,
              claimedIds: _claimedIds,
            );

            return Column(
              children: [
                const CurvedHeader(title: 'Claim Certificates'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 24),
                    children: [
                      const Text(
                        'Use your reward points to unlock\nand claim Global IT Certificates.',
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
                            'Your Points Balance: $availablePoints Points',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...CertificateCatalog.certificates.map((cert) {
                        final claimed = _claimedIds.contains(cert.id);
                        return CertificateRewardCard(
                          certificate: cert,
                          currentPoints: availablePoints,
                          isClaimed: claimed,
                          highlightPulse: nextTarget?.id == cert.id ||
                              (!claimed && cert.isUnlocked(availablePoints)),
                          onClaimTap: () =>
                              _handleClaimTap(cert, availablePoints),
                          onDetailsTap: () async {
                            final wasClaimed =
                                await Navigator.of(context).push<bool>(
                              MaterialPageRoute(
                                builder: (_) => CourseDetailScreen(
                                  certificate: cert,
                                  initiallyClaimed: claimed,
                                ),
                              ),
                            );
                            if (wasClaimed == true && mounted) {
                              setState(() => _claimedIds.add(cert.id));
                            }
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
