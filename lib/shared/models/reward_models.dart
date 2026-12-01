import 'course_model.dart';

enum PointsEntryType {
  referral,
  attendance,
  assignment,
  semesterTest,
}

enum RedemptionStatus { approved, pending, completed }

/// Earned reward points transaction item.
class PointsHistoryItem {
  final String id;
  final String title;
  final String date;
  final int points;
  final PointsEntryType type;

  const PointsHistoryItem({
    required this.id,
    required this.title,
    required this.date,
    required this.points,
    required this.type,
  });
}

/// Redeemed certification course record.
class RedemptionHistoryItem {
  final String id;
  final String certificationTitle;
  final String date;
  final int pointsUsed;
  final RedemptionStatus status;
  final VendorType vendor;

  const RedemptionHistoryItem({
    required this.id,
    required this.certificationTitle,
    required this.date,
    required this.pointsUsed,
    required this.status,
    required this.vendor,
  });
}

/// Certification available for points redemption.
class RedeemableCertification {
  final String id;
  final String title;
  final String subtitle;
  final int requiredPoints;
  final VendorType vendor;

  const RedeemableCertification({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.requiredPoints,
    required this.vendor,
  });
}

/// Academic reward rule item from the Global Certification Reward Points Program.
class RewardRuleItem {
  final String title;
  final String criteria;
  final String rewardLabel;

  const RewardRuleItem({
    required this.title,
    required this.criteria,
    required this.rewardLabel,
  });
}

/// Notification entry for the dashboard bell sheet.
class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final bool isUnread;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    this.isUnread = false,
  });
}
