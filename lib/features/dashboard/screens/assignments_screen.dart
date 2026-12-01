import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/curved_header.dart';

class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      _AssignmentItem(
        title: 'OSPF Multi-Area Lab Configuration',
        course: 'CCNA (Networking)',
        dueDate: 'Due 18 Nov 2025',
        status: 'Evaluated',
        isDone: true,
      ),
      _AssignmentItem(
        title: 'Linux Shell Automation Script',
        course: 'Linux+',
        dueDate: 'Due 25 Nov 2025',
        status: 'Submitted',
        isDone: true,
      ),
      _AssignmentItem(
        title: 'VPC Peering & Security Groups',
        course: 'AWS Cloud',
        dueDate: 'Due 05 Dec 2025',
        status: 'Pending',
        isDone: false,
      ),
      _AssignmentItem(
        title: 'App-ID Firewall Policy Ruleset',
        course: 'Palo Alto',
        dueDate: 'Due 12 Dec 2025',
        status: 'Pending',
        isDone: false,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const CurvedHeader(title: 'Assignments'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoftBlue,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFD5E4FA)),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.assignment_turned_in_rounded,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Complete practical labs and mock interviews to earn additional academic reward points.',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...items.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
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
                              color: AppColors.purpleAccent
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.description_rounded,
                              color: AppColors.purpleAccent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: AppTextStyles.titleMedium,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${item.course} • ${item.dueDate}',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: item.isDone
                                  ? AppColors.surfaceSoftGreen
                                  : AppColors.goldBadgeBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              item.status,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: item.isDone
                                    ? AppColors.successDark
                                    : AppColors.goldBadgeText,
                              ),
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

class _AssignmentItem {
  final String title;
  final String course;
  final String dueDate;
  final String status;
  final bool isDone;

  const _AssignmentItem({
    required this.title,
    required this.course,
    required this.dueDate,
    required this.status,
    required this.isDone,
  });
}
