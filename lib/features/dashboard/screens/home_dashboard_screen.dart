import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/ipst_logo.dart';
import '../../referrals/screens/refer_earn_screen.dart';
import '../../rewards/screens/program_rules_screen.dart';
import '../../rewards/screens/redeem_points_screen.dart';
import '../widgets/academy_showcase_carousel.dart';
import '../widgets/quick_action_tile.dart';
import '../widgets/referral_promo_carousel.dart';
import 'assignments_screen.dart';
import 'attendance_screen.dart';
import 'tests_marks_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  final VoidCallback onOpenDrawer;
  final ValueChanged<int> onSwitchTab;

  const HomeDashboardScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onSwitchTab,
  });

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Notifications', style: AppTextStyles.titleLarge),
                const SizedBox(height: 12),
                ...AppData.notifications.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: item.isUnread
                          ? AppColors.surfaceSoftBlue
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          item.isUnread
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_none_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: AppTextStyles.titleMedium,
                                    ),
                                  ),
                                  Text(
                                    item.timeAgo,
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(item.body, style: AppTextStyles.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const student = AppData.currentStudent;
    final unreadCount =
        AppData.notifications.where((n) => n.isUnread).length;

    return Column(
      children: [
        // Top Brand AppBar matching reference image
        Container(
          decoration: const BoxDecoration(
            gradient: AppColors.headerGradient,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.menu_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed: onOpenDrawer,
                      tooltip: 'Menu',
                    ),
                    const Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: IpstLogo(compact: true),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showNotificationsSheet(context),
                      tooltip: 'Notifications',
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(
                            Icons.notifications_rounded,
                            color: Colors.white,
                            size: 27,
                          ),
                          if (unreadCount > 0)
                            Positioned(
                              right: -2,
                              top: -3,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.error,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$unreadCount',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 16,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Student Profile Header Card above promo slider
                Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => onSwitchTab(3),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.35),
                                width: 2,
                              ),
                            ),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.primaryGradient,
                              ),
                              child: const Center(
                                child: Text(
                                  'RS',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, ${student.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Student ID: ${student.studentId}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => onSwitchTab(2),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.goldBadgeBg,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.amber.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.stars_rounded,
                                    size: 16,
                                    color: AppColors.goldBadgeText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${student.availablePoints} pts',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.goldBadgeText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Hero Referral Banner Carousel
                ReferralPromoCarousel(
                  onReferNow: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ReferEarnScreen(),
                      ),
                    );
                  },
                  onRedeemNow: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RedeemPointsScreen(),
                      ),
                    );
                  },
                  onProgramRules: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProgramRulesScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                // 3x2 Quick Actions Grid matching reference screenshot
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                  children: [
                    QuickActionTile(
                      label: 'My Courses',
                      icon: Icons.menu_book_rounded,
                      iconColor: AppColors.primaryLight,
                      iconBgColor: AppColors.surfaceSoftBlue,
                      onTap: () => onSwitchTab(1),
                    ),
                    QuickActionTile(
                      label: 'My Rewards',
                      icon: Icons.emoji_events_rounded,
                      iconColor: AppColors.amber,
                      iconBgColor: AppColors.goldBadgeBg,
                      onTap: () => onSwitchTab(2),
                    ),
                    QuickActionTile(
                      label: 'Attendance',
                      icon: Icons.calendar_month_rounded,
                      iconColor: AppColors.primary,
                      iconBgColor: AppColors.surfaceSoftBlue,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AttendanceScreen(),
                          ),
                        );
                      },
                    ),
                    QuickActionTile(
                      label: 'Assignments',
                      icon: Icons.assignment_rounded,
                      iconColor: AppColors.purpleAccent,
                      iconBgColor: const Color(0xFFF3E8FF),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AssignmentsScreen(),
                          ),
                        );
                      },
                    ),
                    QuickActionTile(
                      label: 'Tests & Marks',
                      icon: Icons.bar_chart_rounded,
                      iconColor: AppColors.error,
                      iconBgColor: const Color(0xFFFEE2E2),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TestsMarksScreen(),
                          ),
                        );
                      },
                    ),
                    QuickActionTile(
                      label: 'Redeem Points',
                      icon: Icons.layers_rounded,
                      iconColor: AppColors.primaryLight,
                      iconBgColor: AppColors.surfaceSoftBlue,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RedeemPointsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AcademyShowcaseCarousel(
                  onExploreCourses: () => onSwitchTab(1),
                  onViewProgramGuide: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProgramRulesScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
