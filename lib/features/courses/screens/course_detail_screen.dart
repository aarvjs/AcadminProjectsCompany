import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/constants/certificate_catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/models/certificate_model.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/primary_button.dart';

/// Global Certificate details & reward points progress view (UI-only).
class CourseDetailScreen extends StatefulWidget {
  final GlobalCertificate? certificate;
  final bool initiallyClaimed;

  const CourseDetailScreen({
    super.key,
    this.certificate,
    this.initiallyClaimed = false,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late bool _claimed;

  @override
  void initState() {
    super.initState();
    _claimed = widget.initiallyClaimed;
  }

  void _handleClaim(GlobalCertificate cert, int currentPoints) {
    if (_claimed) return;
    final remaining = cert.remainingPoints(currentPoints);

    if (remaining > 0) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Keep Collecting Points'),
          content: Text(
            'You have $currentPoints points. Earn $remaining more reward points to unlock ${cert.name}.',
            style: AppTextStyles.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Claim ${cert.name}?'),
        content: Text(
          'Your reward balance ($currentPoints Points) qualifies for ${cert.name} (${cert.requiredPoints} Points). Confirm to mark this certificate as claimed.',
          style: AppTextStyles.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _claimed = true);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${cert.name} marked as Claimed!'),
                ),
              );
            },
            child: const Text('Confirm Claim'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cert = widget.certificate ?? CertificateCatalog.certificates.first;
    final repo = StudentRepository.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final useLive = repo.isFirebaseReady && repo.isSignedIn;
            final currentPoints = useLive
                ? repo.wallet.availablePoints
                : AppData.currentStudent.availablePoints;
            final remaining = cert.remainingPoints(currentPoints);
            final isReady = !_claimed && cert.isUnlocked(currentPoints);
            final progress = _claimed ? 1.0 : cert.progressFor(currentPoints);

            return Column(
              children: [
                CurvedHeader(
                  title: cert.name,
                  onBack: () => Navigator.of(context).pop(_claimed),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AspectRatio(
                              aspectRatio: 3 / 2,
                              child: Image.asset(
                                cert.imageAsset,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cert.name,
                                    style: AppTextStyles.titleLarge,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${cert.vendorName} • ${cert.examCode} • ${cert.category}',
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.goldBadgeBg,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          '${cert.requiredPoints} Points Required',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.goldBadgeText,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _claimed || isReady
                                              ? AppColors.surfaceSoftGreen
                                              : AppColors.surfaceSoftBlue,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          _claimed
                                              ? 'Claimed'
                                              : isReady
                                                  ? 'Ready to Claim'
                                                  : '$remaining Pts Needed',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: _claimed || isReady
                                                ? AppColors.successDark
                                                : AppColors.primary,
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
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Unlock Progress',
                                  style: AppTextStyles.titleMedium,
                                ),
                                Text(
                                  '$currentPoints / ${cert.requiredPoints} Pts',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0, end: progress),
                              duration: const Duration(milliseconds: 650),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: value,
                                    minHeight: 8,
                                    backgroundColor: AppColors.chipUnselected,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      _claimed || isReady
                                          ? AppColors.success
                                          : AppColors.primary,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _claimed
                                  ? 'Congratulations! You have claimed this certificate.'
                                  : isReady
                                      ? 'Congratulations! Your certificate is ready to claim.'
                                      : 'Only $remaining points left to unlock your certificate!',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _claimed || isReady
                                    ? AppColors.successDark
                                    : AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Certification Overview',
                              style: AppTextStyles.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              cert.shortDescription,
                              style: AppTextStyles.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Certification Domains',
                        style: AppTextStyles.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      ...List.generate(
                        cert.keyTopics.length,
                        (index) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: AppColors.surfaceSoftBlue,
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  cert.keyTopics[index],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      PrimaryButton(
                        label: _claimed
                            ? 'Certificate Claimed'
                            : isReady
                                ? 'Claim Certificate'
                                : 'Need $remaining More Points to Claim',
                        icon: _claimed
                            ? Icons.check_circle_rounded
                            : Icons.workspace_premium_outlined,
                        onPressed:
                            _claimed ? null : () => _handleClaim(cert, currentPoints),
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
