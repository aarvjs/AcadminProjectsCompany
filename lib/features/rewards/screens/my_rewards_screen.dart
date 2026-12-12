import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/constants/certificate_catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/app_models.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/models/certificate_model.dart';
import '../../../shared/models/reward_models.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/status_views.dart';
import '../../courses/screens/course_detail_screen.dart';
import '../widgets/certificate_reward_card.dart';
import '../widgets/points_history_tile.dart';
import 'program_rules_screen.dart';
import 'redeem_points_screen.dart';

enum _RewardsTab { certificates, pointsHistory, claimedHistory }

/// Redesigned Rewards screen showcasing Total Reward Points, motivating
/// progress animations, and all Global IT Certifications to unlock & claim.
class MyRewardsScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const MyRewardsScreen({super.key, this.onBack});

  @override
  State<MyRewardsScreen> createState() => _MyRewardsScreenState();
}

class _MyRewardsScreenState extends State<MyRewardsScreen>
    with SingleTickerProviderStateMixin {
  _RewardsTab _activeTab = _RewardsTab.certificates;
  final Set<String> _claimedCertIds = <String>{};
  late final AnimationController _iconPulseController;

  @override
  void initState() {
    super.initState();
    _iconPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _iconPulseController.dispose();
    super.dispose();
  }

  PointsEntryType _entryType(String activity) {
    final lower = activity.toLowerCase();
    if (lower.contains('referral')) return PointsEntryType.referral;
    if (lower.contains('attendance')) return PointsEntryType.attendance;
    if (lower.contains('test') || lower.contains('exam')) {
      return PointsEntryType.semesterTest;
    }
    return PointsEntryType.assignment;
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Recent';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  PointsHistoryItem _mapTransaction(WalletTransaction tx) {
    final isDebit = tx.direction == 'debit' && tx.pointsDeducted > 0;
    final net = isDebit ? -tx.pointsDeducted : tx.pointsEarned;
    return PointsHistoryItem(
      id: tx.id,
      title: tx.description.isNotEmpty ? tx.description : tx.activity,
      date: '${tx.activity} • ${_formatDate(tx.createdAt)}',
      points: net,
      type: _entryType(tx.activity),
    );
  }

  String _heroMotivatingCopy(
    int availablePoints,
    GlobalCertificate? nextTarget,
    int unlockedCount,
  ) {
    if (nextTarget == null) {
      return 'Congratulations! Every Global IT Certificate is unlocked and ready to claim.';
    }
    final remaining = nextTarget.remainingPoints(availablePoints);
    if (unlockedCount > 0) {
      return '$unlockedCount certificates ready! Only $remaining pts left for ${nextTarget.name}.';
    }
    if (remaining <= 50) {
      return 'Only $remaining points left to unlock ${nextTarget.name}!';
    }
    return 'Keep collecting points to unlock your next certificate.';
  }

  void _handleClaimTap(GlobalCertificate cert, int availablePoints) {
    if (_claimedCertIds.contains(cert.id)) return;
    final remaining = cert.remainingPoints(availablePoints);

    if (remaining > 0) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Collect More Points'),
          content: Text(
            'You have $availablePoints points right now. Only $remaining more points are needed to unlock ${cert.name} (${cert.requiredPoints} Points).',
            style: AppTextStyles.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Keep Going'),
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
          'Your reward balance ($availablePoints Points) is eligible for ${cert.name} (${cert.requiredPoints} Points). Confirm to claim this Global Certificate.',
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
              setState(() => _claimedCertIds.add(cert.id));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Congratulations! ${cert.name} has been marked as Claimed.',
                  ),
                ),
              );
            },
            child: const Text('Claim Certificate'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = StudentRepository.instance;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final useLive = repo.isFirebaseReady && repo.isSignedIn;
        final availablePoints = useLive
            ? repo.wallet.availablePoints
            : AppData.currentStudent.availablePoints;

        final pointsHistory = useLive
            ? repo.transactions.map(_mapTransaction).toList()
            : AppData.pointsHistory;

        final nextTarget = CertificateCatalog.nextTargetFor(
          availablePoints,
          claimedIds: _claimedCertIds,
        );
        final unlockedCount =
            CertificateCatalog.unlockedCountFor(availablePoints);
        final heroProgress = nextTarget == null
            ? 1.0
            : nextTarget.progressFor(availablePoints);

        final claimedCertificates = CertificateCatalog.certificates
            .where((c) => _claimedCertIds.contains(c.id))
            .toList();

        return Column(
          children: [
            CurvedHeader(
              title: 'My Rewards',
              onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
              trailing: IconButton(
                icon:
                    const Icon(Icons.info_outline_rounded, color: Colors.white),
                tooltip: 'Program Rules',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ProgramRulesScreen(),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Premium Total Reward Points Hero Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.24),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ScaleTransition(
                                scale: Tween<double>(begin: 0.94, end: 1.06)
                                    .animate(
                                  CurvedAnimation(
                                    parent: _iconPulseController,
                                    curve: Curves.easeInOut,
                                  ),
                                ),
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          AppColors.gold.withValues(alpha: 0.55),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.emoji_events_rounded,
                                    size: 32,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Total Reward Points',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          TweenAnimationBuilder<int>(
                                            tween: IntTween(
                                              begin: 0,
                                              end: availablePoints,
                                            ),
                                            duration: const Duration(
                                              milliseconds: 850,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            builder: (context, animatedPts, _) {
                                              return Text(
                                                '$animatedPts',
                                                style: const TextStyle(
                                                  fontSize: 36,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
                                                  height: 1.05,
                                                ),
                                              );
                                            },
                                          ),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'Pts',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.gold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (useLive) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Earned ${repo.wallet.totalEarned} • Spent ${repo.wallet.totalSpent}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const RedeemPointsScreen(),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.gold,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Claim',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 15,
                                        color: AppColors.textPrimary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  nextTarget != null
                                      ? 'Next Certificate: ${nextTarget.name}'
                                      : 'All Global Certificates Unlocked!',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                nextTarget != null
                                    ? '$availablePoints / ${nextTarget.requiredPoints} Pts'
                                    : '$unlockedCount / ${CertificateCatalog.certificates.length}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.gold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: heroProgress),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutCubic,
                            builder: (context, val, _) => ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: val,
                                minHeight: 7,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.22),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.gold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _heroMotivatingCopy(
                              availablePoints,
                              nextTarget,
                              unlockedCount,
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Segment Switcher
                    Row(
                      children: [
                        Expanded(
                          child: _TabPill(
                            label: 'Certificates',
                            selected: _activeTab == _RewardsTab.certificates,
                            onTap: () => setState(
                              () => _activeTab = _RewardsTab.certificates,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _TabPill(
                            label: 'Points History',
                            selected: _activeTab == _RewardsTab.pointsHistory,
                            onTap: () => setState(
                              () => _activeTab = _RewardsTab.pointsHistory,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _TabPill(
                            label: 'Claimed',
                            selected: _activeTab == _RewardsTab.claimedHistory,
                            onTap: () => setState(
                              () => _activeTab = _RewardsTab.claimedHistory,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_activeTab == _RewardsTab.certificates) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Global Certificates',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMedium,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSoftBlue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$unlockedCount/${CertificateCatalog.certificates.length} Unlocked',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...CertificateCatalog.certificates.map((cert) {
                        final claimed = _claimedCertIds.contains(cert.id);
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
                              setState(() => _claimedCertIds.add(cert.id));
                            }
                          },
                        );
                      }),
                    ] else if (_activeTab == _RewardsTab.pointsHistory) ...[
                      if (pointsHistory.isEmpty)
                        const EmptyStateView(
                          icon: Icons.stars_rounded,
                          title: 'No points transactions yet',
                          subtitle:
                              'Collect points via referrals, attendance, tasks, and tests.',
                        )
                      else
                        ...pointsHistory
                            .map((entry) => PointsHistoryTile(item: entry)),
                    ] else ...[
                      if (claimedCertificates.isEmpty &&
                          (!useLive || repo.redemptions.isEmpty))
                        const EmptyStateView(
                          icon: Icons.workspace_premium_outlined,
                          title: 'No claimed certificates yet',
                          subtitle:
                              'Collect reward points and claim any unlocked Global IT Certificate.',
                        )
                      else ...[
                        ...claimedCertificates.map(
                          (cert) => _ClaimedCertificateTile(
                            title: cert.name,
                            subtitle:
                                '${cert.vendorName} • ${cert.examCode} • Claimed',
                            pointsUsed: cert.requiredPoints,
                            imageAsset: cert.imageAsset,
                          ),
                        ),
                        if (useLive)
                          ...repo.redemptions.map(
                            (r) => _ClaimedCertificateTile(
                              title: r.prizeName,
                              subtitle: '${_formatDate(r.createdAt)} • ${r.status}',
                              pointsUsed: r.requiredPoints,
                            ),
                          ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.chipUnselected,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _ClaimedCertificateTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final int pointsUsed;
  final String imageAsset;

  const _ClaimedCertificateTile({
    required this.title,
    required this.subtitle,
    required this.pointsUsed,
    this.imageAsset = CertificateCatalog.certificateImageAsset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              imageAsset,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$pointsUsed pts',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoftGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Claimed',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.successDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
