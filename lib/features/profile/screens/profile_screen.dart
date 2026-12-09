import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/student_avatar.dart';
import '../../authentication/screens/login_screen.dart';
import '../../dashboard/screens/attendance_screen.dart';
import '../../dashboard/screens/tests_marks_screen.dart';
import '../../referrals/screens/refer_earn_screen.dart';
import '../../rewards/screens/program_rules_screen.dart';
import '../../rewards/screens/redeem_points_screen.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback? onBack;

  const ProfileScreen({super.key, this.onBack});

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout from IPST Academy?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              if (StudentRepository.instance.isFirebaseReady) {
                await StudentRepository.instance.signOut();
              }
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(96, 42),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> _editPhoneDialog(
    BuildContext context,
    StudentRepository repo,
    String currentPhone,
  ) async {
    final controller = TextEditingController(
      text: currentPhone == 'Not provided' || currentPhone == 'Not Provided'
          ? ''
          : currentPhone,
    );
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Update Mobile Number'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Mobile Number',
              hintText: 'Enter 10-digit mobile number',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      );
      if (saved != true) return;
      final trimmed = controller.text.trim();
      if (trimmed.isEmpty) return;
      await repo.updatePhoneNumber(trimmed);
      messenger.showSnackBar(
        const SnackBar(content: Text('Mobile number updated.')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Unable to update mobile: $e')),
      );
    } finally {
      controller.dispose();
    }
  }

  void _openPurchaseHistory(BuildContext context, StudentRepository repo) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Course Purchase History',
                style: AppTextStyles.titleLarge,
              ),
              const SizedBox(height: 12),
              if (repo.purchases.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No course purchases recorded yet.',
                    style: AppTextStyles.bodyMedium,
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: repo.purchases.length,
                    separatorBuilder: (_, _) => const Divider(height: 16),
                    itemBuilder: (_, idx) {
                      final p = repo.purchases[idx];
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.courseName.isNotEmpty
                                      ? p.courseName
                                      : p.courseId,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${p.paymentMethod} • ${p.paymentStatus} • ${p.enrollmentStatus}',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (p.pointsUsed > 0)
                                Text(
                                  '-${p.pointsUsed} pts',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              if (p.amountPaid > 0)
                                Text(
                                  'Rs ${p.amountPaid}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.successDark,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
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
        final liveStudent = useLive ? repo.currentProfile : null;
        final name = liveStudent?.name ?? AppData.currentStudent.name;
        final studentIdLabel = useLive && liveStudent != null
            ? (liveStudent.referralCode.isNotEmpty
                ? liveStudent.referralCode
                : liveStudent.uid.substring(0, 8).toUpperCase())
            : AppData.currentStudent.studentId;
        final programLabel = useLive && liveStudent != null
            ? '${liveStudent.program} • ${liveStudent.status}'
            : '${AppData.currentStudent.program} • ${AppData.currentStudent.batch}';
        final email = useLive && liveStudent != null
            ? liveStudent.email
            : AppData.currentStudent.email;
        final phone = useLive && liveStudent != null
            ? (liveStudent.phone.isNotEmpty ? liveStudent.phone : 'Not provided')
            : '+91 ${AppData.currentStudent.mobile}';
        final referralCode = useLive && liveStudent != null
            ? liveStudent.referralCode
            : AppData.currentStudent.referralCode;
        final availablePoints = useLive
            ? repo.wallet.availablePoints
            : AppData.currentStudent.availablePoints;
        final admissions = useLive && liveStudent != null
            ? liveStudent.successfulAdmissions
            : AppData.currentStudent.successfulAdmissions;
        final attendancePct = useLive && liveStudent != null
            ? liveStudent.attendancePercentage
            : AppData.currentStudent.attendancePercentage;

        return Column(
          children: [
            CurvedHeader(
              title: 'My Profile',
              onBack: onBack ?? () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 96),
                children: [
                  // Student Identity Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const StudentAvatar(
                              size: 62,
                              borderColor: AppColors.border,
                              borderWidth: 1.5,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: AppTextStyles.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Student ID: $studentIdLabel',
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                  const SizedBox(height: 6),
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
                                      programLabel,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24, color: AppColors.divider),
                        _InfoRow(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: email,
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: useLive
                              ? () => _editPhoneDialog(context, repo, phone)
                              : null,
                          borderRadius: BorderRadius.circular(8),
                          child: _InfoRow(
                            icon: Icons.phone_outlined,
                            label: 'Mobile',
                            value: phone,
                            showEdit: useLive,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.tag_rounded,
                          label: 'Referral Code',
                          value: referralCode,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Quick Stats Strip
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileStatCard(
                          value: '$availablePoints',
                          label: 'Available\nPoints',
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ProfileStatCard(
                          value: '$admissions',
                          label: 'Referral\nAdmissions',
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ProfileStatCard(
                          value: '${attendancePct.toStringAsFixed(0)}%',
                          label: 'Current\nAttendance',
                          color: AppColors.amber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text('Account & Rewards',
                      style: AppTextStyles.titleMedium),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _ProfileMenuTile(
                          icon: Icons.campaign_outlined,
                          title: 'Refer & Earn (20 Points)',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ReferEarnScreen(),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, indent: 52),
                        _ProfileMenuTile(
                          icon: Icons.layers_outlined,
                          title: 'Redeem Reward Points',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const RedeemPointsScreen(),
                              ),
                            );
                          },
                        ),
                        if (useLive) ...[
                          const Divider(height: 1, indent: 52),
                          _ProfileMenuTile(
                            icon: Icons.receipt_long_outlined,
                            title: 'Course Purchase History',
                            onTap: () => _openPurchaseHistory(context, repo),
                          ),
                        ],
                        const Divider(height: 1, indent: 52),
                        _ProfileMenuTile(
                          icon: Icons.info_outline_rounded,
                          title: 'Reward Program Guide & Rules',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ProgramRulesScreen(),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, indent: 52),
                        _ProfileMenuTile(
                          icon: Icons.calendar_today_outlined,
                          title: 'Attendance Record',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AttendanceScreen(),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, indent: 52),
                        _ProfileMenuTile(
                          icon: Icons.bar_chart_rounded,
                          title: 'Semester Tests & Marks',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const TestsMarksScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.logout_rounded,
                          color: AppColors.error),
                      title: const Text(
                        'Logout',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.error,
                      ),
                      onTap: () => _confirmLogout(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showEdit;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showEdit = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 10),
        Text(
          '$label:',
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (showEdit) ...[
          const SizedBox(width: 6),
          const Icon(
            Icons.edit_outlined,
            size: 15,
            color: AppColors.primary,
          ),
        ],
      ],
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _ProfileStatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileMenuTile({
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
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }
}
