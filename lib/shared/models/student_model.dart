/// Student profile representation for UI display.
class StudentProfile {
  final String name;
  final String studentId;
  final String email;
  final String mobile;
  final String program;
  final String batch;
  final String referralCode;
  final int availablePoints;
  final int totalReferrals;
  final int successfulAdmissions;
  final int referralPointsEarned;
  final double attendancePercentage;

  const StudentProfile({
    required this.name,
    required this.studentId,
    required this.email,
    required this.mobile,
    required this.program,
    required this.batch,
    required this.referralCode,
    required this.availablePoints,
    required this.totalReferrals,
    required this.successfulAdmissions,
    required this.referralPointsEarned,
    required this.attendancePercentage,
  });

  String get referralLink => 'https://ipst.ac.in/ref/$referralCode';
}
