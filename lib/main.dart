import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'core/config/firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/student_repository.dart';
import 'features/onboarding/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    StudentRepository.instance.startListening();
  } catch (e) {
    debugPrint('Firebase initialization deferred/failed: $e');
  }
  runApp(const AcademyRewardsApp());
}

class AcademyRewardsApp extends StatelessWidget {
  const AcademyRewardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IPS(T) Academy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
