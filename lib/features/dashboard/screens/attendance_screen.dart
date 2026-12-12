import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/app_models.dart';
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
            final configuredSemesters = repo.semestersForProgram(programName);
            final records = useLive ? repo.attendance : const <AttendanceEntry>[];

            // Build ordered semester cards from Admin-configured Program Semesters
            final Map<String, AttendanceEntry> bySemester = {};
            final List<AttendanceEntry> extraRecords = [];
            for (final r in records) {
              if (r.semester.isNotEmpty) {
                bySemester[r.semester] = r;
              } else {
                extraRecords.add(r);
              }
            }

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
                                    'Earn automatic points based on your semester attendance percentage.',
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
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Semester Attendance',
                              style: AppTextStyles.titleMedium,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSoftBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${configuredSemesters.length} Semesters',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (!useLive)
                        const EmptyStateView(
                          icon: Icons.calendar_month_rounded,
                          title: 'Sign in to sync attendance',
                          subtitle:
                              'Connect to Firebase to view your live semester attendance.',
                        )
                      else ...[
                        ...configuredSemesters.map((sem) {
                          final entry = bySemester[sem];
                          final pctText = entry?.percentage != null
                              ? '${entry!.percentage!.toStringAsFixed(entry.percentage! % 1 == 0 ? 0 : 1)}%'
                              : 'Pending';
                          final qualified =
                              entry != null && entry.pointsAwarded > 0;

                          return _SemesterAttendanceCard(
                            title: sem,
                            subtitle: entry != null
                                ? '${entry.program.isNotEmpty ? entry.program : programName}${entry.date.isNotEmpty ? ' • ${entry.date}' : ''}'
                                : '$programName • Not updated yet',
                            badgeText: pctText,
                            pointsAwarded: entry?.pointsAwarded ?? 0,
                            qualified: qualified,
                            hasRecord: entry != null,
                          );
                        }),
                        ...extraRecords.map((r) {
                          final isSem = r.percentage != null;
                          final pctText = isSem
                              ? '${r.percentage!.toStringAsFixed(r.percentage! % 1 == 0 ? 0 : 1)}%'
                              : r.status;
                          return _SemesterAttendanceCard(
                            title: r.course.isNotEmpty ? r.course : 'Attendance',
                            subtitle: r.date,
                            badgeText: pctText,
                            pointsAwarded: r.pointsAwarded,
                            qualified:
                                r.pointsAwarded > 0 || r.status == 'Present',
                            hasRecord: true,
                          );
                        }),
                      ],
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

class _SemesterAttendanceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badgeText;
  final int pointsAwarded;
  final bool qualified;
  final bool hasRecord;

  const _SemesterAttendanceCard({
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.pointsAwarded,
    required this.qualified,
    required this.hasRecord,
  });

  @override
  Widget build(BuildContext context) {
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
              color: hasRecord
                  ? AppColors.surfaceSoftBlue
                  : AppColors.chipUnselected,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.calendar_month_rounded,
              color: hasRecord ? AppColors.primary : AppColors.textMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  color: !hasRecord
                      ? AppColors.chipUnselected
                      : qualified
                          ? AppColors.surfaceSoftGreen
                          : AppColors.surfaceSoftBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: !hasRecord
                        ? AppColors.textMuted
                        : qualified
                            ? AppColors.successDark
                            : AppColors.primary,
                  ),
                ),
              ),
              if (pointsAwarded > 0) ...[
                const SizedBox(height: 4),
                Text(
                  '+$pointsAwarded pts',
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
  }
}
