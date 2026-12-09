import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/models/course_model.dart';
import '../../../shared/models/reward_models.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/status_views.dart';
import '../widgets/redeem_course_card.dart';

class RedeemPointsScreen extends StatefulWidget {
  const RedeemPointsScreen({super.key});

  @override
  State<RedeemPointsScreen> createState() => _RedeemPointsScreenState();
}

class _RedeemPointsScreenState extends State<RedeemPointsScreen> {
  bool _submitting = false;

  VendorType _vendorFromTitle(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('ccnp')) return VendorType.ccnp;
    if (lower.contains('aws') || lower.contains('cloud')) return VendorType.aws;
    if (lower.contains('linux') || lower.contains('comptia')) {
      return VendorType.comptiaLinux;
    }
    if (lower.contains('palo')) return VendorType.paloAlto;
    if (lower.contains('meraki')) return VendorType.meraki;
    return VendorType.cisco;
  }

  Future<void> _handleRedeemTap(
    RedeemableCertification cert,
    int availablePoints,
    bool useLive,
  ) async {
    if (_submitting) return;
    final hasEnough = availablePoints >= cert.requiredPoints;

    final confirmed = await showDialog<bool>(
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
                onPressed: () => Navigator.of(dialogContext).pop(false),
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
            'Submit a redemption request for ${cert.title} (${cert.requiredPoints} Points)? Your academy coordinator will review and issue your reward.',
            style: AppTextStyles.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(110, 42),
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    if (!useLive) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Redemption request submitted for ${cert.title} (${cert.requiredPoints} Points).',
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await StudentRepository.instance.redeemPrize(rewardId: cert.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Redemption requested for ${cert.title} (${cert.requiredPoints} Points).',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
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
            final items = useLive
                ? repo.rewards
                    .where((r) =>
                        r.status.toLowerCase() == 'active' &&
                        r.availability > 0)
                    .map(
                      (r) => RedeemableCertification(
                        id: r.id,
                        title: r.name,
                        subtitle: r.description.isNotEmpty
                            ? r.description
                            : '${r.availability} remaining',
                        requiredPoints: r.requiredPoints,
                        vendor: _vendorFromTitle(r.name),
                      ),
                    )
                    .toList()
                : AppData.redeemableCertifications;

            return Column(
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
                      if (items.isEmpty)
                        const EmptyStateView(
                          icon: Icons.card_giftcard_rounded,
                          title: 'No prizes available right now',
                          subtitle:
                              'Check back soon for new academy prizes and certifications.',
                        )
                      else
                        ...items.map(
                          (cert) => RedeemCourseCard(
                            certification: cert,
                            availablePoints: availablePoints,
                            onRedeem: () => _handleRedeemTap(
                              cert,
                              availablePoints,
                              useLive,
                            ),
                          ),
                        ),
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
