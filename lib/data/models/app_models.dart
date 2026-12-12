import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? _parseTimestamp(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}

class StudentUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String program;
  final String referralCode;
  final String referralLink;
  final String referredBy;
  final String? pendingReferralCode;
  final List<String> enrolledCourses;
  final int totalPoints;
  final double attendancePercentage;
  final int totalClasses;
  final int presentDays;
  final int absentDays;
  final int totalReferrals;
  final int successfulAdmissions;
  final int referralPointsEarned;
  final String status;

  const StudentUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.program,
    required this.referralCode,
    required this.referralLink,
    required this.referredBy,
    this.pendingReferralCode,
    required this.enrolledCourses,
    required this.totalPoints,
    required this.attendancePercentage,
    required this.totalClasses,
    required this.presentDays,
    required this.absentDays,
    required this.totalReferrals,
    required this.successfulAdmissions,
    required this.referralPointsEarned,
    required this.status,
  });

  factory StudentUser.fromMap(String id, Map<String, dynamic> map) {
    return StudentUser(
      uid: id,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      program: (map['program'] ?? '3-Year Program') as String,
      referralCode: (map['referralCode'] ?? '') as String,
      referralLink: (map['referralLink'] ?? '') as String,
      referredBy: (map['referredBy'] ?? 'Direct Admission') as String,
      pendingReferralCode: map['pendingReferralCode'] as String?,
      enrolledCourses: List<String>.from(map['enrolledCourses'] ?? const []),
      totalPoints: (map['totalPoints'] ?? 0) is int
          ? map['totalPoints'] as int
          : (map['totalPoints'] as num? ?? 0).toInt(),
      attendancePercentage:
          (map['attendancePercentage'] as num? ?? 0).toDouble(),
      totalClasses: (map['totalClasses'] as num? ?? 0).toInt(),
      presentDays: (map['presentDays'] as num? ?? 0).toInt(),
      absentDays: (map['absentDays'] as num? ?? 0).toInt(),
      totalReferrals: (map['totalReferrals'] as num? ?? 0).toInt(),
      successfulAdmissions: (map['successfulAdmissions'] as num? ?? 0).toInt(),
      referralPointsEarned: (map['referralPointsEarned'] as num? ?? 0).toInt(),
      status: (map['status'] ?? 'Active') as String,
    );
  }
}

class WalletSummary {
  final int availablePoints;
  final int totalEarned;
  final int totalSpent;
  final int pendingPoints;

  const WalletSummary({
    required this.availablePoints,
    required this.totalEarned,
    required this.totalSpent,
    required this.pendingPoints,
  });

  factory WalletSummary.empty() => const WalletSummary(
        availablePoints: 0,
        totalEarned: 0,
        totalSpent: 0,
        pendingPoints: 0,
      );

  factory WalletSummary.fromMap(Map<String, dynamic> map) {
    return WalletSummary(
      availablePoints: (map['availablePoints'] as num? ?? 0).toInt(),
      totalEarned: (map['totalEarned'] as num? ?? 0).toInt(),
      totalSpent: (map['totalSpent'] as num? ?? 0).toInt(),
      pendingPoints: (map['pendingPoints'] as num? ?? 0).toInt(),
    );
  }
}

class WalletTransaction {
  final String id;
  final String activity;
  final String direction;
  final int pointsEarned;
  final int pointsDeducted;
  final String description;
  final DateTime? createdAt;

  const WalletTransaction({
    required this.id,
    required this.activity,
    required this.direction,
    required this.pointsEarned,
    required this.pointsDeducted,
    required this.description,
    this.createdAt,
  });

  factory WalletTransaction.fromMap(String id, Map<String, dynamic> map) {
    return WalletTransaction(
      id: id,
      activity: (map['activity'] ?? map['type'] ?? 'Points') as String,
      direction: (map['direction'] ?? 'credit') as String,
      pointsEarned: (map['pointsEarned'] as num? ?? 0).toInt(),
      pointsDeducted: (map['pointsDeducted'] as num? ?? 0).toInt(),
      description: (map['description'] ?? '') as String,
      createdAt: _parseTimestamp(map['createdAt']),
    );
  }
}

class AcademyCourse {
  final String id;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final String duration;
  final int price;
  final int requiredPoints;
  final int purchaseRewardPoints;
  final bool pointsPurchaseEnabled;
  final bool directPurchaseEnabled;
  final bool hybridPurchaseEnabled;
  final String status;

  const AcademyCourse({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.fullDescription,
    required this.duration,
    required this.price,
    required this.requiredPoints,
    required this.purchaseRewardPoints,
    required this.pointsPurchaseEnabled,
    required this.directPurchaseEnabled,
    required this.hybridPurchaseEnabled,
    required this.status,
  });

  factory AcademyCourse.fromMap(String id, Map<String, dynamic> map) {
    return AcademyCourse(
      id: id,
      title: (map['title'] ?? '') as String,
      shortDescription: (map['shortDescription'] ?? '') as String,
      fullDescription: (map['fullDescription'] ?? '') as String,
      duration: (map['duration'] ?? '') as String,
      price: (map['price'] as num? ?? 0).toInt(),
      requiredPoints:
          (map['requiredPoints'] ?? map['rewardPoints'] as num? ?? 0).toInt(),
      purchaseRewardPoints: (map['purchaseRewardPoints'] as num? ?? 0).toInt(),
      pointsPurchaseEnabled: map['pointsPurchaseEnabled'] != false,
      directPurchaseEnabled: map['directPurchaseEnabled'] != false,
      hybridPurchaseEnabled: map['hybridPurchaseEnabled'] == true,
      status: (map['status'] ?? 'Active') as String,
    );
  }
}

class CoursePurchase {
  final String id;
  final String courseId;
  final String courseName;
  final int price;
  final int amountPaid;
  final int pointsUsed;
  final String paymentMethod;
  final String paymentStatus;
  final String enrollmentStatus;
  final DateTime? createdAt;

  const CoursePurchase({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.price,
    required this.amountPaid,
    required this.pointsUsed,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.enrollmentStatus,
    this.createdAt,
  });

  factory CoursePurchase.fromMap(String id, Map<String, dynamic> map) {
    return CoursePurchase(
      id: id,
      courseId: (map['courseId'] ?? '') as String,
      courseName: (map['courseName'] ?? '') as String,
      price: (map['price'] as num? ?? 0).toInt(),
      amountPaid: (map['amountPaid'] as num? ?? 0).toInt(),
      pointsUsed: (map['pointsUsed'] as num? ?? 0).toInt(),
      paymentMethod: (map['paymentMethod'] ?? '') as String,
      paymentStatus: (map['paymentStatus'] ?? 'Paid') as String,
      enrollmentStatus: (map['enrollmentStatus'] ?? 'Enrolled') as String,
      createdAt: _parseTimestamp(map['createdAt']),
    );
  }
}

class ReferralRecord {
  final String id;
  final String code;
  final String referredStudentName;
  final String program;
  final int pointsAwarded;
  final String status;
  final DateTime? createdAt;

  const ReferralRecord({
    required this.id,
    required this.code,
    required this.referredStudentName,
    required this.program,
    required this.pointsAwarded,
    required this.status,
    this.createdAt,
  });

  factory ReferralRecord.fromMap(String id, Map<String, dynamic> map) {
    return ReferralRecord(
      id: id,
      code: (map['code'] ?? '') as String,
      referredStudentName: (map['referredStudentName'] ?? '') as String,
      program: (map['program'] ?? '') as String,
      pointsAwarded: (map['pointsAwarded'] as num? ?? 0).toInt(),
      status: (map['status'] ?? 'Completed') as String,
      createdAt: _parseTimestamp(map['createdAt']),
    );
  }
}

class AttendanceEntry {
  final String id;
  final String course;
  final String date;
  final String status;
  final String semester;
  final String program;
  final double? percentage;
  final int pointsAwarded;

  const AttendanceEntry({
    required this.id,
    required this.course,
    required this.date,
    required this.status,
    this.semester = '',
    this.program = '',
    this.percentage,
    this.pointsAwarded = 0,
  });

  factory AttendanceEntry.fromMap(String id, Map<String, dynamic> map) {
    final rawPct = map['percentage'];
    return AttendanceEntry(
      id: id,
      course: (map['course'] ?? '') as String,
      date: (map['date'] ?? '') as String,
      status: (map['status'] ?? 'Present') as String,
      semester: (map['semester'] ?? '') as String,
      program: (map['program'] ?? '') as String,
      percentage: rawPct is num ? rawPct.toDouble() : null,
      pointsAwarded: (map['pointsAwarded'] as num? ?? 0).toInt(),
    );
  }
}

class AcademyTask {
  final String id;
  final String title;
  final String description;
  final String instructions;
  final String deadline;
  final int rewardPoints;
  final String status;

  const AcademyTask({
    required this.id,
    required this.title,
    required this.description,
    required this.instructions,
    required this.deadline,
    required this.rewardPoints,
    required this.status,
  });

  factory AcademyTask.fromMap(String id, Map<String, dynamic> map) {
    final ptsRaw = map['rewardPoints'];
    final pts = ptsRaw is num
        ? ptsRaw.toInt()
        : (int.tryParse('${ptsRaw ?? 0}') ?? 0);
    return AcademyTask(
      id: id,
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      instructions: (map['instructions'] ?? '').toString(),
      deadline: (map['deadline'] ?? '').toString(),
      rewardPoints: pts,
      status: (map['status'] ?? 'Active').toString(),
    );
  }
}

class TaskSubmission {
  final String id;
  final String taskId;
  final String taskTitle;
  final String responseText;
  final String status;
  final String feedback;
  final int pointsAwarded;

  const TaskSubmission({
    required this.id,
    required this.taskId,
    required this.taskTitle,
    required this.responseText,
    required this.status,
    required this.feedback,
    required this.pointsAwarded,
  });

  factory TaskSubmission.fromMap(String id, Map<String, dynamic> map) {
    final ptsRaw = map['pointsAwarded'];
    final pts = ptsRaw is num
        ? ptsRaw.toInt()
        : (int.tryParse('${ptsRaw ?? 0}') ?? 0);
    return TaskSubmission(
      id: id,
      taskId: (map['taskId'] ?? '').toString(),
      taskTitle: (map['taskTitle'] ?? '').toString(),
      responseText: (map['responseText'] ?? '').toString(),
      status: (map['status'] ?? 'Pending').toString(),
      feedback: (map['feedback'] ?? '').toString(),
      pointsAwarded: pts,
    );
  }
}

class RewardPrize {
  final String id;
  final String name;
  final String description;
  final int requiredPoints;
  final int availability;
  final String status;

  const RewardPrize({
    required this.id,
    required this.name,
    required this.description,
    required this.requiredPoints,
    required this.availability,
    required this.status,
  });

  factory RewardPrize.fromMap(String id, Map<String, dynamic> map) {
    return RewardPrize(
      id: id,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      requiredPoints: (map['requiredPoints'] as num? ?? 0).toInt(),
      availability: (map['availability'] as num? ?? 0).toInt(),
      status: (map['status'] ?? 'Active') as String,
    );
  }
}

class RedemptionRecord {
  final String id;
  final String prizeName;
  final int requiredPoints;
  final String status;
  final DateTime? createdAt;

  const RedemptionRecord({
    required this.id,
    required this.prizeName,
    required this.requiredPoints,
    required this.status,
    this.createdAt,
  });

  factory RedemptionRecord.fromMap(String id, Map<String, dynamic> map) {
    return RedemptionRecord(
      id: id,
      prizeName: (map['prizeName'] ?? '') as String,
      requiredPoints: (map['requiredPoints'] as num? ?? 0).toInt(),
      status: (map['status'] ?? 'Pending') as String,
      createdAt: _parseTimestamp(map['createdAt']),
    );
  }
}

class AcademyProgram {
  final String id;
  final String name;
  final String displayLabel;
  final List<String> semesters;
  final String status;

  const AcademyProgram({
    required this.id,
    required this.name,
    required this.displayLabel,
    required this.semesters,
    this.status = 'Active',
  });

  static const List<AcademyProgram> defaults = [
    AcademyProgram(
      id: 'prog-2-year',
      name: '2-Year Program',
      displayLabel: '2-Year Program (4 Semester Tests)',
      semesters: ['Semester 1', 'Semester 2', 'Semester 3', 'Semester 4'],
    ),
    AcademyProgram(
      id: 'prog-3-year',
      name: '3-Year Program',
      displayLabel: '3-Year Program (6 Semester Tests)',
      semesters: [
        'Semester 1',
        'Semester 2',
        'Semester 3',
        'Semester 4',
        'Semester 5',
        'Semester 6',
      ],
    ),
  ];

  factory AcademyProgram.fromMap(Map<String, dynamic> map) {
    final name = (map['name'] ?? '').toString().trim();
    final label = (map['displayLabel'] ?? name).toString().trim();
    final rawSems = map['semesters'];
    final semesters = rawSems is List
        ? rawSems.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : const <String>['Semester 1', 'Semester 2', 'Semester 3', 'Semester 4'];
    return AcademyProgram(
      id: (map['id'] ?? name).toString(),
      name: name,
      displayLabel: label.isNotEmpty ? label : name,
      semesters: semesters.isNotEmpty
          ? semesters
          : const ['Semester 1', 'Semester 2', 'Semester 3', 'Semester 4'],
      status: (map['status'] ?? 'Active').toString(),
    );
  }
}

class StudentNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  const StudentNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    this.createdAt,
  });

  factory StudentNotification.fromMap(String id, Map<String, dynamic> map) {
    return StudentNotification(
      id: id,
      title: (map['title'] ?? '') as String,
      body: (map['body'] ?? '') as String,
      type: (map['type'] ?? 'general') as String,
      isRead: map['isRead'] == true,
      createdAt: _parseTimestamp(map['createdAt']),
    );
  }
}
