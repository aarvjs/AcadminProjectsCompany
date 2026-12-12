import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/constants/certificate_catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/models/certificate_model.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/status_views.dart';
import '../../rewards/widgets/certificate_reward_card.dart';
import 'course_detail_screen.dart';

enum _CertificateFilter { all, unlocked, locked }

/// Global Certifications showcase & progress tracker replacing course-selling UI.
/// Displays the official provided certificate visual, exam codes, required points,
/// and remaining points toward each Global IT Certification.
class MyCoursesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const MyCoursesScreen({super.key, this.onBack});

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _claimedIds = <String>{};
  _CertificateFilter _filter = _CertificateFilter.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GlobalCertificate> _filteredCertificates(int currentPoints) {
    final byStatus = switch (_filter) {
      _CertificateFilter.all => CertificateCatalog.certificates,
      _CertificateFilter.unlocked => CertificateCatalog.certificates
          .where((c) => c.isUnlocked(currentPoints) || _claimedIds.contains(c.id))
          .toList(),
      _CertificateFilter.locked => CertificateCatalog.certificates
          .where((c) => !c.isUnlocked(currentPoints) && !_claimedIds.contains(c.id))
          .toList(),
    };

    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return byStatus;

    return byStatus
        .where(
          (c) =>
              c.name.toLowerCase().contains(query) ||
              c.vendorName.toLowerCase().contains(query) ||
              c.examCode.toLowerCase().contains(query) ||
              c.category.toLowerCase().contains(query),
        )
        .toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _filter = _CertificateFilter.all;
    });
  }

  void _handleClaimTap(GlobalCertificate cert, int currentPoints) {
    if (_claimedIds.contains(cert.id)) return;
    final remaining = cert.remainingPoints(currentPoints);

    if (remaining > 0) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Collect More Points'),
          content: Text(
            'You currently have $currentPoints points. Only $remaining more points are needed to unlock ${cert.name} (${cert.requiredPoints} Points).',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Got It'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Claim ${cert.name}?'),
        content: Text(
          'You have unlocked ${cert.name} (${cert.requiredPoints} Points). Confirm to mark this certificate as claimed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _claimedIds.add(cert.id));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${cert.name} marked as Claimed!'),
                ),
              );
            },
            child: const Text('Claim Certificate'),
          ),
        ],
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
        final currentPoints = useLive
            ? repo.wallet.availablePoints
            : AppData.currentStudent.availablePoints;
        final certs = _filteredCertificates(currentPoints);
        final nextTarget = CertificateCatalog.nextTargetFor(
          currentPoints,
          claimedIds: _claimedIds,
        );

        return Column(
          children: [
            CurvedHeader(
              title: 'Global Certifications',
              onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
            ),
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
                  hintText: 'Search certificates (CCNA, AWS, Linux+, Azure...)',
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
                    label: 'All Certificates',
                    selected: _filter == _CertificateFilter.all,
                    onTap: () =>
                        setState(() => _filter = _CertificateFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: 'Ready to Claim',
                    selected: _filter == _CertificateFilter.unlocked,
                    onTap: () =>
                        setState(() => _filter = _CertificateFilter.unlocked),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: 'In Progress',
                    selected: _filter == _CertificateFilter.locked,
                    onTap: () =>
                        setState(() => _filter = _CertificateFilter.locked),
                  ),
                ],
              ),
            ),
            Expanded(
              child: certs.isEmpty
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 96),
                      child: EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: _searchQuery.isNotEmpty
                            ? 'No certificates match "$_searchQuery"'
                            : 'No certificates in this category',
                        subtitle:
                            'Try another keyword or clear filters to see all Global IT Certifications.',
                        actionLabel: 'Reset Filters',
                        onAction: _resetFilters,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 96),
                      itemCount: certs.length,
                      itemBuilder: (context, index) {
                        final cert = certs[index];
                        final claimed = _claimedIds.contains(cert.id);
                        return CertificateRewardCard(
                          certificate: cert,
                          currentPoints: currentPoints,
                          isClaimed: claimed,
                          highlightPulse: nextTarget?.id == cert.id ||
                              (!claimed && cert.isUnlocked(currentPoints)),
                          onClaimTap: () =>
                              _handleClaimTap(cert, currentPoints),
                          onDetailsTap: () async {
                            final wasClaimed =
                                await Navigator.of(context).push<bool>(
                              MaterialPageRoute(
                                builder: (_) => CourseDetailScreen(
                                  certificate: cert,
                                  initiallyClaimed: claimed,
                                ),
                              ),
                            );
                            if (wasClaimed == true && mounted) {
                              setState(() => _claimedIds.add(cert.id));
                            }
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
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
