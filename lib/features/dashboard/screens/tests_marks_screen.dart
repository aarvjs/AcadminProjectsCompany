import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/curved_header.dart';

class TestsMarksScreen extends StatelessWidget {
  const TestsMarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const tests = [
      _TestScoreItem(
        title: 'Semester Test 1 (6 Months)',
        marks: '88%',
        reward: '+5 Points (>= 80%)',
        date: '28 Oct 2025',
      ),
      _TestScoreItem(
        title: 'CCNA Module Assessment',
        marks: '84%',
        reward: 'Qualified',
        date: '14 Oct 2025',
      ),
      _TestScoreItem(
        title: 'Mock Interview & Lab Viva',
        marks: '90%',
        reward: 'Additional Points',
        date: '02 Oct 2025',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const CurvedHeader(title: 'Tests & Marks'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                children: [
                  // Semester schedule banner matching reference poster
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Semester Test Schedule',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _ScheduleChip(
                                title: '3-Year Program',
                                subtitle: '6 Semester Tests',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ScheduleChip(
                                title: '2-Year Program',
                                subtitle: '4 Semester Tests',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.emoji_events_rounded,
                          color: AppColors.amber,
                          size: 26,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Score >= 80% to earn 5 Points per Semester. Top 3 candidates in Semester Tests earn up to 10 Points!',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Recent Assessments',
                    style: AppTextStyles.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  ...tests.map(
                    (t) => Container(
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
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.bar_chart_rounded,
                              color: AppColors.error,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.title, style: AppTextStyles.titleMedium),
                                const SizedBox(height: 2),
                                Text(
                                  '${t.date} • ${t.reward}',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            t.marks,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                            ),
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
    );
  }
}

class _ScheduleChip extends StatelessWidget {
  final String title;
  final String subtitle;

  const _ScheduleChip({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _TestScoreItem {
  final String title;
  final String marks;
  final String reward;
  final String date;

  const _TestScoreItem({
    required this.title,
    required this.marks,
    required this.reward,
    required this.date,
  });
}
