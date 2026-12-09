import 'package:cloud_functions/cloud_functions.dart';

/// Direct HTTPS Callable Firebase Cloud Functions client (no REST API layer).
class CloudFunctionsService {
  final FirebaseFunctions _functions;

  CloudFunctionsService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  Future<Map<String, dynamic>> completeStudentRegistration({
    required String fullName,
    required String phone,
    required String email,
    required String program,
    String? referralCode,
  }) async {
    final callable = _functions.httpsCallable('completeStudentRegistration');
    final result = await callable.call<dynamic>({
      'fullName': fullName.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'program': program,
      'referralCode': referralCode?.trim() ?? '',
    });
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<Map<String, dynamic>> processReferralQualification({
    String? referralCode,
  }) async {
    final callable = _functions.httpsCallable('processReferralQualification');
    final result = await callable.call<dynamic>({
      if (referralCode != null && referralCode.trim().isNotEmpty)
        'referralCode': referralCode.trim(),
    });
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<Map<String, dynamic>> purchaseCourseWithPoints({
    required String courseId,
  }) async {
    final callable = _functions.httpsCallable('purchaseCourseWithPoints');
    final result = await callable.call<dynamic>({'courseId': courseId});
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<Map<String, dynamic>> createRazorpayOrder({
    required String courseId,
    int pointsToUse = 0,
  }) async {
    final callable = _functions.httpsCallable('createRazorpayOrder');
    final result = await callable.call<dynamic>({
      'courseId': courseId,
      'pointsToUse': pointsToUse,
    });
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<Map<String, dynamic>> verifyRazorpayPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    final callable = _functions.httpsCallable('verifyRazorpayPayment');
    final result = await callable.call<dynamic>({
      'orderId': orderId,
      'paymentId': paymentId,
      'signature': signature,
    });
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<Map<String, dynamic>> submitTaskResponse({
    required String taskId,
    required String responseText,
  }) async {
    final callable = _functions.httpsCallable('submitTaskResponse');
    final result = await callable.call<dynamic>({
      'taskId': taskId,
      'responseText': responseText.trim(),
    });
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<Map<String, dynamic>> requestPrizeRedemption({
    required String rewardId,
    required String requestId,
  }) async {
    final callable = _functions.httpsCallable('requestPrizeRedemption');
    final result = await callable.call<dynamic>({
      'rewardId': rewardId,
      'requestId': requestId,
    });
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<void> registerFcmToken(String token) async {
    final callable = _functions.httpsCallable('registerFcmToken');
    await callable.call<dynamic>({'token': token});
  }
}
