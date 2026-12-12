import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/widgets/ipst_logo.dart';
import '../../../shared/widgets/student_avatar.dart';
import '../../authentication/screens/login_screen.dart';
import '../../referrals/screens/refer_earn_screen.dart';
import '../../rewards/screens/program_rules_screen.dart';
import '../../rewards/screens/redeem_points_screen.dart';
import '../screens/attendance_screen.dart';
import '../screens/tests_marks_screen.dart';

/// Side navigation drawer accessible from the Home Dashboard menu button.
class DashboardDrawer extends StatelessWidget {
  final ValueChanged<int> onSelectTab;

  const DashboardDrawer({
    super.key,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    final repo = StudentRepository.instance;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final useLive = repo.isFirebaseReady && repo.isSignedIn;
        final liveProfile = useLive ? repo.currentProfile : null;
        final name = liveProfile?.name ?? AppData.currentStudent.name;
        final subLabel = useLive && liveProfile != null
            ? (liveProfile.referralCode.isNotEmpty
                ? 'Code: ${liveProfile.referralCode}'
                : liveProfile.email)
            : 'ID: ${AppData.currentStudent.studentId}';

        return Drawer(
          backgroundColor: AppColors.surface,
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const IpstLogo(compact: true),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          const StudentAvatar(
                            size: 48,
                            borderColor: Colors.white,
                            borderWidth: 2,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  subLabel,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      _DrawerItem(
                        icon: Icons.home_outlined,
                        title: 'Home Dashboard',
                        onTap: () {
                          Navigator.of(context).pop();
                          onSelectTab(0);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.workspace_premium_outlined,
                        title: 'Global Certificates',
                        onTap: () {
                          Navigator.of(context).pop();
                          onSelectTab(1);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.card_giftcard_outlined,
                        title: 'My Rewards',
                        onTap: () {
                          Navigator.of(context).pop();
                          onSelectTab(2);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.campaign_outlined,
                        title: 'Refer & Earn (20 Points)',
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ReferEarnScreen(),
                            ),
                          );
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.layers_outlined,
                        title: 'Claim Certificates',
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RedeemPointsScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 20, indent: 16, endIndent: 16),
                      _DrawerItem(
                        icon: Icons.calendar_today_outlined,
                        title: 'Attendance',
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AttendanceScreen(),
                            ),
                          );
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.bar_chart_rounded,
                        title: 'Tests & Marks',
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TestsMarksScreen(),
                            ),
                          );
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.info_outline_rounded,
                        title: 'Reward Program Rules',
                        onTap: () {
                          Navigator.of(context).pop();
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
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.logout_rounded, color: AppColors.error),
                  title: const Text(
                    'Logout',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                  onTap: () async {
                    await repo.signOut();
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'IPST Academy • Student App',
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }
}
