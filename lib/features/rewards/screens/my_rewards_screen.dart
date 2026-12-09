import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/app_models.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/models/course_model.dart';
import '../../../shared/models/reward_models.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/status_views.dart';
import '../../../shared/widgets/vendor_badge.dart';
import '../widgets/points_history_tile.dart';
import 'program_rules_screen.dart';
import 'redeem_points_screen.dart';

class MyRewardsScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const MyRewardsScreen({super.key, this.onBack});

  @override
  State<MyRewardsScreen> createState() => _MyRewardsScreenState();
}

class _MyRewardsScreenState extends State<MyRewardsScreen> {
  bool _showPointsHistory = true;

  PointsEntryType _entryType(String activity) {
    final lower = activity.toLowerCase();
    if (lower.contains('referral')) return PointsEntryType.referral;
    if (lower.contains('attendance')) return PointsEntryType.attendance;
    if (lower.contains('test') || lower.contains('exam')) {
      return PointsEntryType.semesterTest;
    }
    return PointsEntryType.assignment;
  }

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

  RedemptionHistoryItem _mapRedemption(RedemptionRecord r) {
    final lower = r.status.toLowerCase();
    final status = lower == 'approved'
        ? RedemptionStatus.approved
        : lower == 'completed' || lower == 'fulfilled'
            ? RedemptionStatus.completed
            : RedemptionStatus.pending;
    return RedemptionHistoryItem(
      id: r.id,
      certificationTitle: r.prizeName,
      date: _formatDate(r.createdAt),
      pointsUsed: r.requiredPoints,
      status: status,
      vendor: _vendorFromTitle(r.prizeName),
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
        final redemptionHistory = useLive
            ? repo.redemptions.map(_mapRedemption).toList()
            : AppData.redemptionHistory;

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
                  children: [
                    // Available Points Hero Card matching reference design
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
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
                      child: Row(
                        children: [
                          Container(
                            width: 66,
                            height: 66,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              size: 42,
                              color: AppColors.gold,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Available Points',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$availablePoints',
                                  style: const TextStyle(
                                    fontSize: 38,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    height: 1.08,
                                  ),
                                ),
                                if (useLive) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Earned ${repo.wallet.totalEarned} • Spent ${repo.wallet.totalSpent}${repo.wallet.pendingPoints > 0 ? ' • Pending ${repo.wallet.pendingPoints}' : ''}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const RedeemPointsScreen(),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(24),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.gold,
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Redeem Now',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 16,
                                          color: AppColors.textPrimary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Segment Pill Switcher
                    Row(
                      children: [
                        Expanded(
                          child: _TabPill(
                            label: 'Points History',
                            selected: _showPointsHistory,
                            onTap: () =>
                                setState(() => _showPointsHistory = true),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TabPill(
                            label: 'Redemption History',
                            selected: !_showPointsHistory,
                            onTap: () =>
                                setState(() => _showPointsHistory = false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_showPointsHistory)
                      pointsHistory.isEmpty
                          ? const EmptyStateView(
                              icon: Icons.stars_rounded,
                              title: 'No points transactions yet',
                              subtitle:
                                  'Earn points via referrals, attendance, tasks, and course purchases.',
                            )
                          : Column(
                              children: pointsHistory
                                  .map(
                                      (entry) => PointsHistoryTile(item: entry))
                                  .toList(),
                            )
                    else if (redemptionHistory.isEmpty)
                      const EmptyStateView(
                        icon: Icons.redeem_rounded,
                        title: 'No redemptions yet',
                        subtitle:
                            'Redeem your earned points for global tech certifications.',
                      )
                    else
                      ...redemptionHistory
                          .map((item) => _RedemptionTile(item: item)),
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
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.chipUnselected,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _RedemptionTile extends StatelessWidget {
  final RedemptionHistoryItem item;

  const _RedemptionTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final statusLabel = switch (item.status) {
      RedemptionStatus.approved => 'Approved',
      RedemptionStatus.pending => 'Pending',
      RedemptionStatus.completed => 'Completed',
    };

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
          VendorBadge(vendor: item.vendor, width: 64, height: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.certificationTitle,
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.date} • -$statusLabel',
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '-${item.pointsUsed} pts',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoftGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusLabel,
                  style: const TextStyle(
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
