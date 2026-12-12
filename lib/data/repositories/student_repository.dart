import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/app_models.dart';
import '../services/cloud_functions_service.dart';
import '../services/fcm_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

/// Centralized student session, live Firestore streams, and Cloud Function
/// mutations. Keeps Firebase logic completely out of UI widgets.
class StudentRepository extends ChangeNotifier {
  StudentRepository._();
  static final StudentRepository instance = StudentRepository._();

  FirebaseAuthService? _auth;
  FirestoreService? _firestore;
  CloudFunctionsService? _functions;
  FcmService? _fcm;

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  void _ensureServices() {
    if (!isFirebaseReady) {
      throw StateError('Firebase has not been initialized.');
    }
    _auth ??= FirebaseAuthService();
    _firestore ??= FirestoreService();
    _functions ??= CloudFunctionsService();
    _fcm ??= FcmService(functions: _functions);
  }

  final List<StreamSubscription<dynamic>> _subs = [];
  StreamSubscription<User?>? _authSub;

  bool isLoading = false;
  String? errorMessage;

  User? firebaseUser;
  StudentUser? student;
  WalletSummary wallet = WalletSummary.empty();
  List<WalletTransaction> transactions = const [];
  List<AcademyCourse> courses = const [];
  List<CoursePurchase> purchases = const [];
  List<ReferralRecord> referrals = const [];
  List<AttendanceEntry> attendance = const [];
  List<AcademyTask> tasks = const [];
  List<TaskSubmission> taskSubmissions = const [];
  List<RewardPrize> rewards = const [];
  List<RedemptionRecord> redemptions = const [];
  List<StudentNotification> notifications = const [];
  List<AcademyProgram> programs = AcademyProgram.defaults;

  final Set<String> _autoProvisionedUids = <String>{};
  bool _isRegistering = false;

  bool get isSignedIn => firebaseUser != null;
  bool get isEmailVerified => firebaseUser?.emailVerified ?? false;

  /// Derives a complete student profile whenever a user is signed in with
  /// Firebase Auth, even while Firestore provisioning is syncing.
  StudentUser? get currentProfile {
    if (student != null) return student;
    final user = firebaseUser;
    if (user == null) return null;

    final email = user.email ?? '';
    final rawPrefix =
        email.contains('@') ? email.split('@').first : 'student';
    final formattedPrefix = rawPrefix
        .split(RegExp(r'[._-]+'))
        .where((s) => s.isNotEmpty)
        .map((s) => '${s[0].toUpperCase()}${s.substring(1)}')
        .join(' ');
    final displayName = (user.displayName?.trim().isNotEmpty == true)
        ? user.displayName!.trim()
        : (formattedPrefix.isNotEmpty ? formattedPrefix : 'Academy Student');
    final uidSuffix =
        user.uid.length >= 6 ? user.uid.substring(0, 6).toUpperCase() : user.uid.toUpperCase();
    final refCode = 'IPST$uidSuffix';

    return StudentUser(
      uid: user.uid,
      name: displayName,
      email: email,
      phone: user.phoneNumber ?? '',
      program: '3-Year Program',
      referralCode: refCode,
      referralLink: 'https://ipst.ac.in/register?ref=$refCode',
      referredBy: 'Direct Admission',
      enrolledCourses: const [],
      totalPoints: wallet.availablePoints,
      attendancePercentage: 0,
      totalClasses: 0,
      presentDays: 0,
      absentDays: 0,
      totalReferrals: 0,
      successfulAdmissions: 0,
      referralPointsEarned: 0,
      status: 'Active',
    );
  }

  void startListening() {
    if (!isFirebaseReady || _authSub != null) return;
    _ensureServices();
    firebaseUser = _auth!.currentUser;
    if (firebaseUser != null) {
      _bindUserStreams(firebaseUser!.uid);
      _fcm?.initializeForUser();
    }
    _authSub = _auth!.authStateChanges().listen((user) {
      firebaseUser = user;
      _cancelDataStreams();
      if (user != null) {
        _bindUserStreams(user.uid);
        _fcm?.initializeForUser();
      } else {
        _resetData();
      }
      notifyListeners();
    });
  }

  void _cancelDataStreams() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
  }

  void _resetData() {
    student = null;
    wallet = WalletSummary.empty();
    transactions = const [];
    courses = const [];
    purchases = const [];
    referrals = const [];
    attendance = const [];
    tasks = const [];
    taskSubmissions = const [];
    rewards = const [];
    redemptions = const [];
    notifications = const [];
    programs = AcademyProgram.defaults;
    errorMessage = null;
  }

  void _bindUserStreams(String uid) {
    final fs = _firestore!;
    isLoading = true;
    errorMessage = null;

    _subs.addAll([
      fs.watchStudent(uid).listen((val) {
        student = val;
        isLoading = false;
        if (val == null &&
            !_isRegistering &&
            !_autoProvisionedUids.contains(uid) &&
            firebaseUser != null &&
            (firebaseUser!.email?.isNotEmpty ?? false)) {
          _autoProvisionedUids.add(uid);
          _ensureStudentProvisioned(firebaseUser!);
        }
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchWallet(uid).listen((val) {
        wallet = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchTransactions(uid).listen((val) {
        transactions = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchCourses().listen((val) {
        courses = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchPurchases(uid).listen((val) {
        purchases = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchReferrals(uid).listen((val) {
        referrals = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchAttendance(uid).listen((val) {
        attendance = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchActiveTasks().listen((val) {
        tasks = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchTaskSubmissions(uid).listen((val) {
        taskSubmissions = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchRewards().listen((val) {
        rewards = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchRedemptions(uid).listen((val) {
        redemptions = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchNotifications(uid).listen((val) {
        notifications = val;
        notifyListeners();
      }, onError: _handleStreamError),
      fs.watchPrograms().listen((val) {
        programs = val;
        notifyListeners();
      }, onError: (_) {}),
    ]);
  }

  List<String> get activeProgramLabels {
    final labels = programs
        .where((p) => p.status == 'Active')
        .map((p) => p.displayLabel.isNotEmpty ? p.displayLabel : p.name)
        .toList();
    return labels.isNotEmpty
        ? labels
        : const [
            '2-Year Program (4 Semester Tests)',
            '3-Year Program (6 Semester Tests)',
          ];
  }

  List<String> semestersForProgram(String programName) {
    final target = programName.trim().toLowerCase();
    for (final prog in programs) {
      final base = prog.name.trim().toLowerCase();
      final label = prog.displayLabel.trim().toLowerCase();
      if (target == base ||
          target == label ||
          target.startsWith(base) ||
          label.startsWith(target)) {
        return prog.semesters;
      }
    }
    if (target.startsWith('2-year')) {
      return const ['Semester 1', 'Semester 2', 'Semester 3', 'Semester 4'];
    }
    return const [
      'Semester 1',
      'Semester 2',
      'Semester 3',
      'Semester 4',
      'Semester 5',
      'Semester 6',
    ];
  }

  void _handleStreamError(Object error) {
    errorMessage = error.toString();
    isLoading = false;
    notifyListeners();
  }

  Future<void> _ensureStudentProvisioned(User user) async {
    final profile = currentProfile;
    if (profile == null || profile.email.isEmpty) return;
    try {
      await _functions?.completeStudentRegistration(
        fullName: profile.name,
        phone: profile.phone.isNotEmpty ? profile.phone : 'Not Provided',
        email: profile.email,
        program: profile.program,
      );
      await user.getIdToken(true);
    } on FirebaseFunctionsException catch (e) {
      if (_shouldFallbackProvision(e.code)) {
        try {
          await _firestore?.provisionInitialStudentProfile(
            uid: user.uid,
            fullName: profile.name,
            email: profile.email,
            phone: profile.phone.isNotEmpty ? profile.phone : 'Not Provided',
            program: profile.program,
          );
        } catch (_) {}
      }
    } catch (_) {
      try {
        await _firestore?.provisionInitialStudentProfile(
          uid: user.uid,
          fullName: profile.name,
          email: profile.email,
          phone: profile.phone.isNotEmpty ? profile.phone : 'Not Provided',
          program: profile.program,
        );
      } catch (_) {}
    }
  }

  bool _shouldFallbackProvision(String code) {
    final normalized = code.toLowerCase();
    return normalized == 'not-found' ||
        normalized == 'unimplemented' ||
        normalized == 'unavailable' ||
        normalized == 'internal' ||
        normalized == 'unknown';
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _ensureServices();
    final cred = await _auth!.signInWithEmail(email: email, password: password);
    firebaseUser = cred.user;
    await firebaseUser?.getIdToken(true);
    notifyListeners();
  }

  Future<void> registerStudent({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String program,
    String? referralCode,
  }) async {
    _ensureServices();
    _isRegistering = true;
    try {
      final cred = await _auth!.registerWithEmail(email: email, password: password);
      firebaseUser = cred.user;
      final uid = cred.user?.uid;
      if (uid != null) {
        _autoProvisionedUids.add(uid);
      }
      await cred.user?.updateDisplayName(fullName.trim());

      try {
        await _functions!.completeStudentRegistration(
          fullName: fullName,
          phone: phone,
          email: email,
          program: program,
          referralCode: referralCode,
        );
        await _auth!.currentUser?.getIdToken(true);
      } on FirebaseFunctionsException catch (e) {
        if (_shouldFallbackProvision(e.code) && uid != null) {
          await _firestore!.provisionInitialStudentProfile(
            uid: uid,
            fullName: fullName,
            email: email,
            phone: phone,
            program: program,
            referralCode: referralCode,
          );
        } else {
          rethrow;
        }
      } catch (e) {
        final msg = e.toString().toLowerCase();
        if (uid != null &&
            (msg.contains('not_found') ||
                msg.contains('not-found') ||
                msg.contains('unimplemented') ||
                msg.contains('unavailable'))) {
          await _firestore!.provisionInitialStudentProfile(
            uid: uid,
            fullName: fullName,
            email: email,
            phone: phone,
            program: program,
            referralCode: referralCode,
          );
        } else {
          rethrow;
        }
      }

      await _auth!.sendEmailVerification();
      notifyListeners();
    } finally {
      _isRegistering = false;
    }
  }

  Future<void> updatePhoneNumber(String phone) async {
    _ensureServices();
    final uid = firebaseUser?.uid;
    if (uid == null) return;
    await _firestore!.updateStudentPhone(uid, phone);
  }

  Future<bool> verifyAndClaimReferral() async {
    _ensureServices();
    final verified = await _auth!.reloadAndCheckEmailVerified();
    firebaseUser = _auth!.currentUser;
    if (verified && (student?.pendingReferralCode?.isNotEmpty ?? false)) {
      try {
        await _functions!.processReferralQualification();
      } catch (_) {
        // Cloud Functions may not be deployed yet on Spark plan;
        // pending referral remains visible in Admin Panel for 1-click approval.
      }
    }
    notifyListeners();
    return verified;
  }

  Future<void> resendVerificationEmail() async {
    _ensureServices();
    await _auth!.sendEmailVerification();
  }

  Future<void> sendPasswordReset(String email) async {
    _ensureServices();
    await _auth!.sendPasswordResetEmail(email);
  }

  Future<bool> purchaseCourseWithPoints(String courseId) async {
    _ensureServices();
    final course = courses.where((c) => c.id == courseId).firstOrNull;
    try {
      await _functions!.purchaseCourseWithPoints(courseId: courseId);
      return true;
    } on FirebaseFunctionsException catch (e) {
      if (_shouldFallbackProvision(e.code) &&
          course != null &&
          firebaseUser != null) {
        final profile = currentProfile;
        await _firestore!.requestCoursePointsEnrollment(
          uid: firebaseUser!.uid,
          studentName: profile?.name ?? 'Student',
          studentEmail: profile?.email ?? (firebaseUser!.email ?? ''),
          course: course,
        );
        return false;
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createRazorpayOrder({
    required String courseId,
    int pointsToUse = 0,
  }) async {
    _ensureServices();
    return _functions!.createRazorpayOrder(
      courseId: courseId,
      pointsToUse: pointsToUse,
    );
  }

  Future<void> verifyRazorpayPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    _ensureServices();
    await _functions!.verifyRazorpayPayment(
      orderId: orderId,
      paymentId: paymentId,
      signature: signature,
    );
  }

  Future<void> refreshTasks() async {
    if (!isFirebaseReady || !isSignedIn) return;
    _ensureServices();
    try {
      tasks = await _firestore!.fetchActiveTasksOnce();
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> submitTask({
    required String taskId,
    required String responseText,
  }) async {
    _ensureServices();
    final task = tasks.where((t) => t.id == taskId).firstOrNull;
    try {
      await _functions!.submitTaskResponse(
        taskId: taskId,
        responseText: responseText,
      );
    } on FirebaseFunctionsException catch (e) {
      if (_shouldFallbackProvision(e.code) &&
          task != null &&
          firebaseUser != null) {
        final profile = currentProfile;
        await _firestore!.submitPendingTaskResponse(
          uid: firebaseUser!.uid,
          studentName: profile?.name ?? 'Student',
          task: task,
          responseText: responseText,
        );
      } else {
        rethrow;
      }
    }
  }

  Future<void> redeemPrize({
    required String rewardId,
  }) async {
    _ensureServices();
    final uid = firebaseUser?.uid ?? 'guest';
    await _functions!.requestPrizeRedemption(
      rewardId: rewardId,
      requestId: '${rewardId}_${uid}_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  Future<void> markNotificationRead(String notificationId) async {
    _ensureServices();
    await _firestore!.markNotificationRead(notificationId);
  }

  Future<void> signOut() async {
    if (!isFirebaseReady) return;
    _ensureServices();
    await _auth!.signOut();
  }
}
