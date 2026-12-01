import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/course_model.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/status_views.dart';
import '../widgets/course_card.dart';
import 'course_detail_screen.dart';

enum _CourseFilter { all, inProgress, completed }

class MyCoursesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const MyCoursesScreen({super.key, this.onBack});

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  _CourseFilter _filter = _CourseFilter.all;

  List<CourseItem> get _filteredCourses {
    switch (_filter) {
      case _CourseFilter.all:
        return AppData.courses;
      case _CourseFilter.inProgress:
        return AppData.courses
            .where((c) => c.status == CourseStatus.inProgress)
            .toList();
      case _CourseFilter.completed:
        return AppData.courses
            .where((c) => c.status == CourseStatus.completed)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final courses = _filteredCourses;

    return Column(
      children: [
        CurvedHeader(
          title: 'My Courses',
          onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 14),
          child: Row(
            children: [
              _FilterChipButton(
                label: 'All Courses',
                selected: _filter == _CourseFilter.all,
                onTap: () => setState(() => _filter = _CourseFilter.all),
              ),
              const SizedBox(width: 8),
              _FilterChipButton(
                label: 'In Progress',
                selected: _filter == _CourseFilter.inProgress,
                onTap: () => setState(() => _filter = _CourseFilter.inProgress),
              ),
              const SizedBox(width: 8),
              _FilterChipButton(
                label: 'Completed',
                selected: _filter == _CourseFilter.completed,
                onTap: () => setState(() => _filter = _CourseFilter.completed),
              ),
            ],
          ),
        ),
        Expanded(
          child: courses.isEmpty
              ? EmptyStateView(
                  icon: Icons.school_outlined,
                  title: 'No courses in this category',
                  subtitle: 'Switch filters to view your active or completed courses.',
                  actionLabel: 'Show All Courses',
                  onAction: () => setState(() => _filter = _CourseFilter.all),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    return CourseCard(
                      course: course,
                      onViewDetails: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CourseDetailScreen(course: course),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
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
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
