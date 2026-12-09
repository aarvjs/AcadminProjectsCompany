import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/app_models.dart';
import '../../../data/repositories/student_repository.dart';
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

  VendorType _vendorFromTitle(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('ccnp')) return VendorType.ccnp;
    if (lower.contains('aws') || lower.contains('cloud')) return VendorType.aws;
    if (lower.contains('linux') || lower.contains('comptia')) {
      return VendorType.comptiaLinux;
    }
    if (lower.contains('palo')) return VendorType.paloAlto;
    if (lower.contains('meraki')) return VendorType.meraki;
    return VendorType.cisco;
  }

  List<_CourseEntry> _buildEntries(StudentRepository repo) {
    final useLive = repo.isFirebaseReady && repo.isSignedIn;
    if (!useLive) {
      return AppData.courses
          .map((c) => _CourseEntry(item: c))
          .toList();
    }

    final enrolledIds = <String>{
      ...?repo.student?.enrolledCourses,
      ...repo.purchases.map((p) => p.courseId),
    };

    return repo.courses
        .where((c) => c.status.toLowerCase() == 'active')
        .map((c) {
      final purchase = repo.purchases
          .where((p) => p.courseId == c.id)
          .firstOrNull;
      final isCompleted =
          purchase?.enrollmentStatus.toLowerCase() == 'completed';
      final isEnrolled = enrolledIds.contains(c.id);
      return _CourseEntry(
        liveCourse: c,
        item: CourseItem(
          id: c.id,
          title: c.title,
          shortTitle: c.title.length > 24
              ? '${c.title.substring(0, 21)}...'
              : c.title,
          duration: c.duration.isEmpty ? 'Self-Paced' : c.duration,
          category: isEnrolled
              ? 'Enrolled'
              : c.price > 0
                  ? 'Rs ${c.price}'
                  : 'Academy Course',
          points: c.requiredPoints > 0 ? c.requiredPoints : c.purchaseRewardPoints,
          vendor: _vendorFromTitle(c.title),
          status:
              isCompleted ? CourseStatus.completed : CourseStatus.inProgress,
          progress: isCompleted
              ? 1.0
              : isEnrolled
                  ? 0.45
                  : 0.0,
          description: c.fullDescription.isNotEmpty
              ? c.fullDescription
              : c.shortDescription,
          modules: const [],
        ),
      );
    }).toList();
  }

  List<_CourseEntry> _filteredEntries(StudentRepository repo) {
    final entries = _buildEntries(repo);
    final byStatus = switch (_filter) {
      _CourseFilter.all => entries,
      _CourseFilter.inProgress =>
        entries.where((e) => e.item.status == CourseStatus.inProgress),
      _CourseFilter.completed =>
        entries.where((e) => e.item.status == CourseStatus.completed),
    };

    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return byStatus.toList();

    return byStatus
        .where(
          (e) =>
              e.item.title.toLowerCase().contains(query) ||
              e.item.shortTitle.toLowerCase().contains(query) ||
              e.item.category.toLowerCase().contains(query) ||
              e.item.duration.toLowerCase().contains(query),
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
    final repo = StudentRepository.instance;
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final entries = _filteredEntries(repo);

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
                    onTap: () =>
                        setState(() => _filter = _CourseFilter.inProgress),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: 'Completed',
                    selected: _filter == _CourseFilter.completed,
                    onTap: () =>
                        setState(() => _filter = _CourseFilter.completed),
                  ),
                ],
              ),
            ),
            Expanded(
              child: entries.isEmpty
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
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return CourseCard(
                          course: entry.item,
                          onViewDetails: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CourseDetailScreen(
                                  course: entry.item,
                                  liveCourse: entry.liveCourse,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _CourseEntry {
  final CourseItem item;
  final AcademyCourse? liveCourse;

  const _CourseEntry({required this.item, this.liveCourse});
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
