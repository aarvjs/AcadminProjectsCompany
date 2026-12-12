/// UI model representing an IPST Academy Global IT Certification.
/// Structured so future Admin Panel / Firestore updates can map cleanly
/// into this model without changing UI widgets.
class GlobalCertificate {
  final String id;
  final String name;
  final String vendorName;
  final String examCode;
  final String category;
  final String shortDescription;
  final int requiredPoints;
  final String imageAsset;
  final List<String> keyTopics;

  const GlobalCertificate({
    required this.id,
    required this.name,
    required this.vendorName,
    required this.examCode,
    required this.category,
    required this.shortDescription,
    required this.requiredPoints,
    required this.imageAsset,
    required this.keyTopics,
  });

  int remainingPoints(int currentPoints) {
    final diff = requiredPoints - currentPoints;
    return diff > 0 ? diff : 0;
  }

  double progressFor(int currentPoints) {
    if (requiredPoints <= 0) return 1.0;
    return (currentPoints / requiredPoints).clamp(0.0, 1.0);
  }

  bool isUnlocked(int currentPoints) => currentPoints >= requiredPoints;
}
