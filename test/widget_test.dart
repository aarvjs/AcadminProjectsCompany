import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:academy_rewards/core/theme/app_theme.dart';
import 'package:academy_rewards/features/authentication/screens/referral_registration_screen.dart';
import 'package:academy_rewards/features/authentication/screens/signup_choice_screen.dart';
import 'package:academy_rewards/features/authentication/screens/student_registration_screen.dart';
import 'package:academy_rewards/features/dashboard/screens/main_shell_screen.dart';
import 'package:academy_rewards/features/onboarding/screens/onboarding_screen.dart';
import 'package:academy_rewards/features/referrals/screens/refer_earn_screen.dart';
import 'package:academy_rewards/features/rewards/screens/redeem_points_screen.dart';
import 'package:academy_rewards/main.dart';

void main() {
  testWidgets('SplashScreen renders themed IPST Academy and transitions to Onboarding',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AcademyRewardsApp());

    expect(find.text('IPST'), findsOneWidget);
    expect(find.text('Academy'), findsOneWidget);
    expect(find.text('Be Technical Be Professional'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Student Login'), findsOneWidget);
  });

  testWidgets('OnboardingScreen renders cleanly on 360x640 with 1.25x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.25),
          ),
          child: child!,
        ),
        home: const OnboardingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Next'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Signup choice screen opens student & referral registration forms',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SignupChoiceScreen(),
      ),
    );

    expect(find.text('Join IPST Academy'), findsOneWidget);
    expect(find.text('New Student Registration'), findsOneWidget);
    expect(find.text('Register Through Referral'), findsOneWidget);

    await tester.tap(find.text('Register Through Referral'));
    await tester.pumpAndSettle();
    expect(find.text('Earn 20 Reward Points'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Student Registration'));
    await tester.pumpAndSettle();
    expect(find.text('Student Details'), findsOneWidget);
  });

  testWidgets('Referral registration validates empty fields cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ReferralRegistrationScreen(),
      ),
    );

    final submitBtn = find.text('Complete Referral Sign Up');
    await tester.ensureVisible(submitBtn);
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Referral code or link is required'), findsOneWidget);
    expect(find.text('Full name is required'), findsOneWidget);
  });

  testWidgets('Student registration renders form fields without overflow on 360dp',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const StudentRegistrationScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final submitBtn = find.text('Register Student');
    await tester.ensureVisible(submitBtn);
    await tester.pumpAndSettle();
    expect(submitBtn, findsOneWidget);
  });

  testWidgets(
      'MainShellScreen renders floating nav, Home showcase, and Course search cleanly at 360x640',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.25),
          ),
          child: child!,
        ),
        home: const MainShellScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hello, Rahul Sharma'), findsOneWidget);
    expect(find.text('Student ID: IPST25001'), findsOneWidget);

    final showcaseTitle = find.text('Explore IPST Academy');
    await tester.ensureVisible(showcaseTitle);
    await tester.pumpAndSettle();
    expect(showcaseTitle, findsOneWidget);
    expect(find.text('Hands-On IT & Networking Labs'), findsOneWidget);

    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('My Courses'), findsAtLeastNWidgets(1));
    expect(find.text('CCNA (Networking)'), findsOneWidget);

    // Search courses
    await tester.enterText(find.byType(TextField), 'AWS');
    await tester.pumpAndSettle();
    expect(find.text('AWS Cloud'), findsOneWidget);
    expect(find.text('CCNA (Networking)'), findsNothing);

    await tester.enterText(find.byType(TextField), 'xyz_none');
    await tester.pumpAndSettle();
    expect(find.text('Reset Filters'), findsOneWidget);
    await tester.tap(find.text('Reset Filters'));
    await tester.pumpAndSettle();
    expect(find.text('CCNA (Networking)'), findsOneWidget);

    await tester.tap(find.text('Rewards'));
    await tester.pumpAndSettle();
    expect(find.text('My Rewards'), findsAtLeastNWidgets(1));
    expect(find.text('120'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets('ReferEarnScreen and RedeemPointsScreen render cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ReferEarnScreen(),
      ),
    );
    expect(find.text('https://ipst.ac.in/ref/RAHUL245'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const RedeemPointsScreen(),
      ),
    );
    expect(find.text('CCNA'), findsOneWidget);
    expect(find.text('AWS Cloud'), findsOneWidget);
    expect(find.text('120 Points'), findsOneWidget);
  });
}
