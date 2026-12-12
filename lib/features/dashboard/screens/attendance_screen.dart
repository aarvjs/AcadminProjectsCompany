import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/status_views.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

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
            final attendancePct = useLive
                ? (repo.student?.attendancePercentage ?? 0)
                : AppData.currentStudent.attendancePercentage;
            final programName = useLive
                ? (repo.student?.program ?? '3-Year Program')
                : AppData.currentStudent.program;
            final records = useLive ? repo.attendance : null;

            return Column(
              children: [
                const CurvedHeader(title: 'Attendance'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.gold.withValues(alpha: 0.6),
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${attendancePct.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Overall Attendance',
                                    style: TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    programName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Score 80%+ or 90%+ per semester to earn automatic attendance bonus points.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Semester Attendance Summary',
                        style: AppTextStyles.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      if (records != null && records.isEmpty)
                        const EmptyStateView(
                          icon: Icons.calendar_month_rounded,
                          title: 'No attendance marked yet',
                          subtitle:
                              'Your semester attendance percentages & points will appear here once updated.',
                        )
                      else if (records != null)
                        ...records.map((r) {
                          final isSemesterRecord =
                              r.percentage != null || r.semester.isNotEmpty;
                          final title = r.semester.isNotEmpty
                              ? r.semester
                              : r.course;
                          final subtitle = r.program.isNotEmpty
                              ? '${r.program}${r.date.isNotEmpty ? ' • ${r.date}' : ''}'
                              : r.date;
                          final pctText = r.percentage != null
                              ? '${r.percentage!.toStringAsFixed(r.percentage! % 1 == 0 ? 0 : 1)}%'
                              : r.status;
                          final qualified = isSemesterRecord
                              ? (r.pointsAwarded > 0 || r.status == 'Qualified')
                              : r.status == 'Present';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSoftBlue,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.calendar_month_rounded,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: qualified
                                            ? AppColors.surfaceSoftGreen
                                            : AppColors.surfaceSoftBlue,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        pctText,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: qualified
                                              ? AppColors.successDark
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    if (r.pointsAwarded > 0) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        '+${r.pointsAwarded} pts',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.goldBadgeText,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          );
                        })
                      else
                        const EmptyStateView(
                          icon: Icons.calendar_month_rounded,
                          title: 'Sign in to sync attendance',
                          subtitle:
                              'Connect to Firebase to view live semester attendance.',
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
