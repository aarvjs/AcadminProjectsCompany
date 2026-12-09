import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/app_models.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/models/course_model.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/vendor_badge.dart';
import '../../rewards/screens/redeem_points_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final CourseItem course;
  final AcademyCourse? liveCourse;

  const CourseDetailScreen({
    super.key,
    required this.course,
    this.liveCourse,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  bool _submitting = false;
  String? _statusMessage;
  bool _isError = false;

  Future<void> _buyWithPoints(AcademyCourse liveCourse) async {
    final repo = StudentRepository.instance;
    final available = repo.wallet.availablePoints;
    final required = liveCourse.requiredPoints;

    if (available < required) {
      final needed = required - available;
      final canPayCash = liveCourse.directPurchaseEnabled ||
          liveCourse.hybridPurchaseEnabled;
      final action = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Insufficient Points'),
          content: Text(
            'You currently have $available points, and this course requires $required points ($needed more points needed).\n\nEarn $needed more points through referrals, attendance & tasks — or purchase this course directly${liveCourse.price > 0 ? ' for Rs ${liveCourse.price}' : ''}.',
            style: AppTextStyles.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('cancel'),
              child: const Text('OK'),
            ),
            if (canPayCash && liveCourse.price > 0)
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop('buy'),
                child: Text('Purchase (Rs ${liveCourse.price})'),
              ),
          ],
        ),
      );
      if (action == 'buy' && mounted) {
        await _initiateRazorpayOrder(liveCourse);
      }
      return;
    }

    setState(() {
      _submitting = true;
      _statusMessage = null;
      _isError = false;
    });
    try {
      final immediate = await repo.purchaseCourseWithPoints(liveCourse.id);
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _statusMessage = immediate
            ? 'Course unlocked using ${liveCourse.requiredPoints} reward points.'
            : 'Points enrollment request submitted (${liveCourse.requiredPoints} points). Your course will unlock as soon as admin confirms.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _isError = true;
        _statusMessage =
            'Unable to process enrollment right now. Please try again shortly.';
      });
    }
  }

  Future<void> _initiateRazorpayOrder(AcademyCourse liveCourse) async {
    final repo = StudentRepository.instance;
    int pointsToUse = 0;
    if (liveCourse.hybridPurchaseEnabled && repo.wallet.availablePoints > 0) {
      final maxPts = repo.wallet.availablePoints < liveCourse.requiredPoints
          ? repo.wallet.availablePoints
          : liveCourse.requiredPoints;
      final selected = await showDialog<int>(
        context: context,
        builder: (ctx) {
          bool usePoints = false;
          return StatefulBuilder(
            builder: (ctx, setDialogState) => AlertDialog(
              title: const Text('Select Payment Mode'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Course fee: Rs ${liveCourse.price}'),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: usePoints,
                    onChanged: (v) =>
                        setDialogState(() => usePoints = v ?? false),
                    title: Text('Apply $maxPts wallet points (Hybrid)'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(null),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.of(ctx).pop(usePoints ? maxPts : 0),
                  child: const Text('Create Order'),
                ),
              ],
            ),
          );
        },
      );
      if (selected == null || !mounted) return;
      pointsToUse = selected;
    }

    setState(() {
      _submitting = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final order = await repo.createRazorpayOrder(
        courseId: liveCourse.id,
        pointsToUse: pointsToUse,
      );
      if (!mounted) return;
      setState(() => _submitting = false);

      final orderId = (order['orderId'] ?? '').toString();
      final amountPaise = (order['amount'] as num? ?? 0).toInt();
      final keyId = (order['keyId'] ?? '').toString();

      await _showPaymentVerificationDialog(
        orderId: orderId,
        amountRs: (amountPaise / 100).round(),
        keyId: keyId,
      );
    } catch (error) {
      if (!mounted) return;
      final raw = error.toString().toLowerCase();
      setState(() {
        _submitting = false;
        _isError = true;
        _statusMessage = (raw.contains('not-found') ||
                raw.contains('not_found') ||
                raw.contains('unimplemented') ||
                raw.contains('internal'))
            ? 'Online payment gateway requires Firebase Cloud Functions deployment. Please contact IPS(T) Academy desk to complete your direct purchase.'
            : error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _showPaymentVerificationDialog({
    required String orderId,
    required int amountRs,
    required String keyId,
  }) async {
    final paymentCtrl = TextEditingController();
    final signatureCtrl = TextEditingController();
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Razorpay Order Created'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order ID: $orderId'),
                Text('Payable Amount: Rs $amountRs'),
                if (keyId.isNotEmpty) Text('Gateway Key: $keyId'),
                const SizedBox(height: 10),
                const Text(
                  'Enter the Razorpay Payment ID and Signature after checkout to verify server-side:',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: paymentCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Razorpay Payment ID',
                    hintText: 'pay_...',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: signatureCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Razorpay Signature',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Verify Payment'),
            ),
          ],
        ),
      );

      if (confirmed != true || !mounted) return;
      final payId = paymentCtrl.text.trim();
      final sig = signatureCtrl.text.trim();
      if (payId.isEmpty || sig.isEmpty) {
        setState(() {
          _isError = true;
          _statusMessage = 'Payment ID and signature are required to verify.';
        });
        return;
      }

      setState(() {
        _submitting = true;
        _statusMessage = null;
        _isError = false;
      });
      await StudentRepository.instance.verifyRazorpayPayment(
        orderId: orderId,
        paymentId: payId,
        signature: sig,
      );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _statusMessage = 'Payment verified and course enrolled.';
      });
    } catch (error) {
      if (!mounted) return;
      final raw = error.toString().toLowerCase();
      setState(() {
        _submitting = false;
        _isError = true;
        _statusMessage = (raw.contains('not-found') ||
                raw.contains('not_found') ||
                raw.contains('unimplemented') ||
                raw.contains('internal'))
            ? 'Online payment gateway requires Firebase Cloud Functions deployment. Please contact IPS(T) Academy desk to complete your direct purchase.'
            : error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      paymentCtrl.dispose();
      signatureCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final repo = StudentRepository.instance;
    final useLive = repo.isFirebaseReady && repo.isSignedIn;
    final liveCourse = widget.liveCourse ??
        repo.courses.where((c) => c.id == course.id).firstOrNull;
    final student = repo.student;
    final isEnrolled = useLive &&
        ((student?.enrolledCourses.contains(course.id) ?? false) ||
            repo.purchases.any((p) =>
                p.courseId == course.id &&
                p.enrollmentStatus.toLowerCase() == 'enrolled'));
    final isPendingEnrollment = useLive &&
        !isEnrolled &&
        repo.purchases.any((p) =>
            p.courseId == course.id &&
            p.enrollmentStatus.toLowerCase() == 'pending');
    final isCompleted = course.status == CourseStatus.completed;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) => Column(
            children: [
              CurvedHeader(title: course.shortTitle),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          VendorBadge(
                            vendor: course.vendor,
                            width: 90,
                            height: 60,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  course.title,
                                  style: AppTextStyles.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${course.duration} • ${course.category}',
                                  style: AppTextStyles.bodyMedium,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.goldBadgeBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${liveCourse?.requiredPoints ?? course.points} Points',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.goldBadgeText,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isCompleted || isEnrolled
                                            ? AppColors.surfaceSoftGreen
                                            : AppColors.surfaceSoftBlue,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        isCompleted
                                            ? 'Completed'
                                            : isEnrolled
                                                ? 'Enrolled'
                                                : useLive
                                                    ? 'Available'
                                                    : 'In Progress',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isCompleted || isEnrolled
                                              ? AppColors.successDark
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    if (liveCourse != null &&
                                        liveCourse.price > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceSoftBlue,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Rs ${liveCourse.price}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Course Progress',
                                style: AppTextStyles.titleMedium,
                              ),
                              Text(
                                '${(course.progress * 100).round()}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: course.progress,
                              minHeight: 8,
                              backgroundColor: AppColors.chipUnselected,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isCompleted
                                    ? AppColors.success
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Overview',
                            style: AppTextStyles.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            liveCourse?.fullDescription.isNotEmpty == true
                                ? liveCourse!.fullDescription
                                : course.description,
                            style: AppTextStyles.bodyLarge,
                          ),
                          if (liveCourse != null &&
                              liveCourse.purchaseRewardPoints > 0) ...[
                            const SizedBox(height: 10),
                            Text(
                              'Earn +${liveCourse.purchaseRewardPoints} bonus reward points upon purchase.',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.successDark,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isError
                              ? const Color(0xFFFEF2F2)
                              : AppColors.surfaceSoftGreen,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isError
                                ? const Color(0xFFFCA5A5)
                                : AppColors.success,
                          ),
                        ),
                        child: Text(
                          _statusMessage!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _isError
                                ? const Color(0xFF991B1B)
                                : AppColors.successDark,
                          ),
                        ),
                      ),
                    ],
                    if (course.modules.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Curriculum Modules',
                        style: AppTextStyles.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      ...List.generate(
                        course.modules.length,
                        (index) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: AppColors.surfaceSoftBlue,
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  course.modules[index],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (!useLive)
                      PrimaryButton(
                        label: 'Redeem With ${course.points} Points',
                        icon: Icons.workspace_premium_outlined,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RedeemPointsScreen(),
                            ),
                          );
                        },
                      )
                    else if (isEnrolled)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSoftGreen,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.success),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              color: AppColors.successDark,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'You are enrolled in this course',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.successDark,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (isPendingEnrollment)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.goldBadgeBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.amber.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.hourglass_top_rounded,
                              color: AppColors.goldBadgeText,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Enrollment Request Pending Approval',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldBadgeText,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (liveCourse != null) ...[
                      if (liveCourse.pointsPurchaseEnabled &&
                          liveCourse.requiredPoints > 0)
                        PrimaryButton(
                          label: _submitting
                              ? 'Processing...'
                              : 'Enroll With ${liveCourse.requiredPoints} Points',
                          icon: Icons.workspace_premium_outlined,
                          onPressed: _submitting
                              ? null
                              : () => _buyWithPoints(liveCourse),
                        ),
                      if (liveCourse.directPurchaseEnabled ||
                          liveCourse.hybridPurchaseEnabled) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _submitting
                              ? null
                              : () => _initiateRazorpayOrder(liveCourse),
                          icon: const Icon(Icons.payment_rounded),
                          label: Text(
                            liveCourse.hybridPurchaseEnabled
                                ? 'Pay / Hybrid Checkout (Rs ${liveCourse.price})'
                                : 'Pay Rs ${liveCourse.price}',
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
