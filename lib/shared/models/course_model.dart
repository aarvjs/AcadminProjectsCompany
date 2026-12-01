enum CourseStatus { inProgress, completed }

enum VendorType { cisco, comptiaLinux, aws, paloAlto, meraki, ccnp }

/// Course catalog and enrolled course item matching reference screens.
class CourseItem {
  final String id;
  final String title;
  final String shortTitle;
  final String duration;
  final String category;
  final int points;
  final VendorType vendor;
  final CourseStatus status;
  final double progress;
  final String description;
  final List<String> modules;

  const CourseItem({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.duration,
    required this.category,
    required this.points,
    required this.vendor,
    required this.status,
    required this.progress,
    required this.description,
    required this.modules,
  });
}
