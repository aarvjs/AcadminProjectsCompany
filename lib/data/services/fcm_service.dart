import 'package:firebase_messaging/firebase_messaging.dart';
import 'cloud_functions_service.dart';

/// Configures Firebase Cloud Messaging permissions and syncs device tokens.
class FcmService {
  final FirebaseMessaging _messaging;
  final CloudFunctionsService _functions;

  FcmService({
    FirebaseMessaging? messaging,
    CloudFunctionsService? functions,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _functions = functions ?? CloudFunctionsService();

  Future<void> initializeForUser() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _functions.registerFcmToken(token);
      }

      _messaging.onTokenRefresh.listen((newToken) {
        if (newToken.isNotEmpty) {
          _functions.registerFcmToken(newToken);
        }
      });
    } catch (_) {
      // Ignore FCM registration errors on unsupported emulators/desktop targets.
    }
  }
}
