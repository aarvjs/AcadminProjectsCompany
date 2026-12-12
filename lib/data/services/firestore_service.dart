import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_models.dart';

/// Direct Cloud Firestore queries and real-time streams for the student app.
class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  Stream<StudentUser?> watchStudent(String uid) {
    return _db.collection('students').doc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return StudentUser.fromMap(snap.id, snap.data()!);
    });
  }

  Stream<WalletSummary> watchWallet(String uid) {
    return _db.collection('wallets').doc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return WalletSummary.empty();
      return WalletSummary.fromMap(snap.data()!);
    });
  }

  String _generateReferralCode(String fullName, String uid) {
    final cleaned = fullName.replaceAll(RegExp(r'[^a-zA-Z]'), '').toUpperCase();
    final prefix =
        cleaned.length >= 4 ? cleaned.substring(0, 4) : cleaned.padRight(4, 'X');
    final suffix = uid.length >= 4
        ? uid.substring(uid.length - 4).toUpperCase()
        : uid.toUpperCase().padRight(4, '0');
    return '$prefix$suffix';
  }

  /// Creates the initial zero-point student records if Cloud Functions are not
  /// deployed yet. Firestore rules enforce role='student' and all zero balances.
  Future<void> provisionInitialStudentProfile({
    required String uid,
    required String fullName,
    required String email,
    required String phone,
    required String program,
    String? referralCode,
  }) async {
    final studentRef = _db.collection('students').doc(uid);
    final existing = await studentRef.get();
    if (existing.exists) return;

    final generatedCode = _generateReferralCode(fullName, uid);
    final trimmedRef = referralCode?.trim().toUpperCase() ?? '';
    final normalizedEmail = email.trim().toLowerCase();

    final batch = _db.batch();
    batch.set(_db.collection('users').doc(uid), {
      'uid': uid,
      'role': 'student',
      'name': fullName.trim(),
      'email': normalizedEmail,
      'phone': phone.trim(),
      'status': 'Active',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(studentRef, {
      'id': uid,
      'uid': uid,
      'name': fullName.trim(),
      'email': normalizedEmail,
      'phone': phone.trim(),
      'program': program.trim().isNotEmpty ? program.trim() : '3-Year Program',
      'referralCode': generatedCode,
      'referralLink': 'https://ipst.ac.in/register?ref=$generatedCode',
      'pendingReferralCode': trimmedRef.isNotEmpty ? trimmedRef : null,
      'referredBy':
          trimmedRef.isNotEmpty ? 'Pending Verification' : 'Direct Admission',
      'enrolledCourses': <String>[],
      'totalPoints': 0,
      'attendancePercentage': 0,
      'totalReferrals': 0,
      'successfulAdmissions': 0,
      'referralPointsEarned': 0,
      'status': 'Active',
      'role': 'student',
      'fcmTokens': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(_db.collection('wallets').doc(uid), {
      'studentId': uid,
      'availablePoints': 0,
      'totalEarned': 0,
      'totalSpent': 0,
      'pendingPoints': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (trimmedRef.isNotEmpty) {
      batch.set(_db.collection('referrals').doc(uid), {
        'id': uid,
        'code': trimmedRef,
        'referringStudentId': '',
        'referringStudentName': 'Pending Verification',
        'referredStudentId': uid,
        'referredStudentName': fullName.trim(),
        'program': program.trim().isNotEmpty ? program.trim() : '3-Year Program',
        'pointsAwarded': 0,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  Stream<List<WalletTransaction>> watchTransactions(String uid) {
    return _db
        .collection('pointTransactions')
        .where('studentId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => WalletTransaction.fromMap(d.id, d.data()))
          .toList();
      list.sort(
        (a, b) => (b.createdAt ?? DateTime(1970))
            .compareTo(a.createdAt ?? DateTime(1970)),
      );
      return list;
    });
  }

  Stream<List<AcademyCourse>> watchCourses() {
    return _db.collection('courses').snapshots().map(
          (snap) => snap.docs
              .map((d) => AcademyCourse.fromMap(d.id, d.data()))
              .where((c) => c.status == 'Active')
              .toList(),
        );
  }

  Stream<List<CoursePurchase>> watchPurchases(String uid) {
    return _db
        .collection('coursePurchases')
        .where('studentId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => CoursePurchase.fromMap(d.id, d.data()))
          .toList();
      list.sort(
        (a, b) => (b.createdAt ?? DateTime(1970))
            .compareTo(a.createdAt ?? DateTime(1970)),
      );
      return list;
    });
  }

  Stream<List<ReferralRecord>> watchReferrals(String uid) {
    return _db
        .collection('referrals')
        .where('referringStudentId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => ReferralRecord.fromMap(d.id, d.data()))
          .toList();
      list.sort(
        (a, b) => (b.createdAt ?? DateTime(1970))
            .compareTo(a.createdAt ?? DateTime(1970)),
      );
      return list;
    });
  }

  Stream<List<AttendanceEntry>> watchAttendance(String uid) {
    return _db
        .collection('attendance')
        .where('studentId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => AttendanceEntry.fromMap(d.id, d.data()))
          .toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Stream<List<AcademyTask>> watchActiveTasks() {
    return _db
        .collection('tasks')
        .where('status', isEqualTo: 'Active')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => AcademyTask.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<List<AcademyTask>> fetchActiveTasksOnce() async {
    final snap = await _db
        .collection('tasks')
        .where('status', isEqualTo: 'Active')
        .get();
    return snap.docs.map((d) => AcademyTask.fromMap(d.id, d.data())).toList();
  }

  Stream<List<TaskSubmission>> watchTaskSubmissions(String uid) {
    return _db
        .collection('taskSubmissions')
        .where('studentId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => TaskSubmission.fromMap(d.id, d.data()))
          .toList();
      return list;
    });
  }

  Stream<List<RewardPrize>> watchRewards() {
    return _db
        .collection('rewards')
        .where('status', isEqualTo: 'Active')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => RewardPrize.fromMap(d.id, d.data())).toList(),
        );
  }

  Stream<List<RedemptionRecord>> watchRedemptions(String uid) {
    return _db
        .collection('redemptions')
        .where('studentId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => RedemptionRecord.fromMap(d.id, d.data()))
          .toList();
      list.sort(
        (a, b) => (b.createdAt ?? DateTime(1970))
            .compareTo(a.createdAt ?? DateTime(1970)),
      );
      return list;
    });
  }

  Stream<List<AcademyProgram>> watchPrograms() {
    return _db
        .collection('settings')
        .doc('programs')
        .snapshots()
        .map((snap) {
      if (!snap.exists) return AcademyProgram.defaults;
      final raw = snap.data()?['programs'];
      if (raw is! List || raw.isEmpty) return AcademyProgram.defaults;
      final parsed = raw
          .whereType<Map>()
          .map((m) => AcademyProgram.fromMap(Map<String, dynamic>.from(m)))
          .where((p) => p.name.isNotEmpty && p.status == 'Active')
          .toList();
      return parsed.isNotEmpty ? parsed : AcademyProgram.defaults;
    });
  }

  Stream<List<StudentNotification>> watchNotifications(String uid) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => StudentNotification.fromMap(d.id, d.data()))
          .toList();
      list.sort(
        (a, b) => (b.createdAt ?? DateTime(1970))
            .compareTo(a.createdAt ?? DateTime(1970)),
      );
      return list;
    });
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _db.collection('notifications').doc(notificationId).update({
      'isRead': true,
      'readAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateStudentPhone(String uid, String phone) async {
    await _db.collection('students').doc(uid).update({
      'phone': phone.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Submits a 0-risk pending points-enrollment request when Cloud Functions
  /// are not deployed yet. Admin approves & deducts points atomically.
  Future<void> requestCoursePointsEnrollment({
    required String uid,
    required String studentName,
    required String studentEmail,
    required AcademyCourse course,
  }) async {
    final docId = '${uid}_${course.id}';
    await _db.collection('coursePurchases').doc(docId).set({
      'id': docId,
      'studentId': uid,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'courseId': course.id,
      'courseName': course.title,
      'price': course.price,
      'amountPaid': 0,
      'pointsUsed': course.requiredPoints,
      'paymentMethod': 'Points',
      'paymentStatus': 'Pending',
      'enrollmentStatus': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Submits a 0-point Pending task response directly to Firestore when
  /// Cloud Functions are not deployed yet. Admin reviews & awards points.
  Future<void> submitPendingTaskResponse({
    required String uid,
    required String studentName,
    required AcademyTask task,
    required String responseText,
  }) async {
    final docId = '${task.id}_$uid';
    await _db.collection('taskSubmissions').doc(docId).set({
      'id': docId,
      'taskId': task.id,
      'taskTitle': task.title,
      'studentId': uid,
      'studentName': studentName,
      'responseText': responseText.trim(),
      'status': 'Pending',
      'feedback': '',
      'pointsAwarded': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
