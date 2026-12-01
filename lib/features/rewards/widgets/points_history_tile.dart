import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/reward_models.dart';

/// Points transaction list row matching the My Rewards reference screen.
class PointsHistoryTile extends StatelessWidget {
  final PointsHistoryItem item;

  const PointsHistoryTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final badge = _badgeForType(item.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: badge.color,
              shape: BoxShape.circle,
            ),
            child: Icon(badge.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.date,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '+${item.points}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  _HistoryBadgeStyle _badgeForType(PointsEntryType type) {
    switch (type) {
      case PointsEntryType.referral:
        return const _HistoryBadgeStyle(
          color: AppColors.success,
          icon: Icons.add_rounded,
        );
      case PointsEntryType.attendance:
        return const _HistoryBadgeStyle(
          color: AppColors.purpleAccent,
          icon: Icons.fact_check_rounded,
        );
      case PointsEntryType.assignment:
        return const _HistoryBadgeStyle(
          color: AppColors.primaryLight,
          icon: Icons.assignment_rounded,
        );
      case PointsEntryType.semesterTest:
        return const _HistoryBadgeStyle(
          color: AppColors.amber,
          icon: Icons.star_rounded,
        );
    }
  }
}

class _HistoryBadgeStyle {
  final Color color;
  final IconData icon;

  const _HistoryBadgeStyle({required this.color, required this.icon});
}
