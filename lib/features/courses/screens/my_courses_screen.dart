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
  final TextEditingController _searchController = TextEditingController();
  _CourseFilter _filter = _CourseFilter.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CourseItem> get _filteredCourses {
    final byStatus = switch (_filter) {
      _CourseFilter.all => AppData.courses,
      _CourseFilter.inProgress =>
        AppData.courses.where((c) => c.status == CourseStatus.inProgress),
      _CourseFilter.completed =>
        AppData.courses.where((c) => c.status == CourseStatus.completed),
    };

    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return byStatus.toList();

    return byStatus
        .where(
          (c) =>
              c.title.toLowerCase().contains(query) ||
              c.shortTitle.toLowerCase().contains(query) ||
              c.category.toLowerCase().contains(query) ||
              c.duration.toLowerCase().contains(query),
        )
        .toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _filter = _CourseFilter.all;
    });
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
        // Search Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            textInputAction: TextInputAction.search,
            style: const TextStyle(
              fontSize: 14.5,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'Search courses (CCNA, AWS, Linux+...)',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide:
                    const BorderSide(color: AppColors.border, width: 1.1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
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
              ? SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 96),
                  child: EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: _searchQuery.isNotEmpty
                        ? 'No courses match "$_searchQuery"'
                        : 'No courses in this category',
                    subtitle:
                        'Try another keyword or clear filters to see all available courses.',
                    actionLabel: 'Reset Filters',
                    onAction: _resetFilters,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 96),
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
