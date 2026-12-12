import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:academy_rewards/core/theme/app_theme.dart';
import 'package:academy_rewards/features/authentication/screens/referral_registration_screen.dart';
import 'package:academy_rewards/features/authentication/screens/signup_choice_screen.dart';
import 'package:academy_rewards/features/authentication/screens/student_registration_screen.dart';
import 'package:academy_rewards/features/dashboard/screens/main_shell_screen.dart';
import 'package:academy_rewards/features/onboarding/screens/onboarding_screen.dart';
import 'package:academy_rewards/features/referrals/screens/refer_earn_screen.dart';
import 'package:academy_rewards/features/rewards/screens/program_rules_screen.dart';
import 'package:academy_rewards/features/rewards/screens/redeem_points_screen.dart';
import 'package:academy_rewards/main.dart';

void main() {
  testWidgets('SplashScreen renders themed IPST Academy and transitions to Onboarding',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AcademyRewardsApp());

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Be Technical Be Professional'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Student Login'), findsOneWidget);
  });

  testWidgets('OnboardingScreen renders 5-certificate circle with bounce and centered text on 360x640 with 1.25x text scale',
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
    await tester.pump(const Duration(milliseconds: 400));

    // Logo + 5 circular certificate thumbnails = 6 images on slide 1
    expect(find.byType(Image), findsAtLeastNWidgets(6));
    expect(find.text('Next'), findsOneWidget);
    await tester.tap(find.text('Next'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Next'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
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
      'MainShellScreen renders floating nav, Home showcase, Certificates search, and Rewards cleanly at 360x640',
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
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Hello, Rahul Sharma'), findsOneWidget);
    expect(find.text('Student ID: IPST25001'), findsOneWidget);

    final showcaseTitle = find.text('Explore IPST Academy');
    await tester.ensureVisible(showcaseTitle);
    await tester.pump(const Duration(milliseconds: 200));
    expect(showcaseTitle, findsOneWidget);
    expect(find.text('Hands-On IT & Networking Labs'), findsOneWidget);

    await tester.tap(find.text('Certificates').last);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.text('Global Certifications'), findsAtLeastNWidgets(1));

    // Search certificates
    await tester.enterText(find.byType(TextField), 'AWS');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('AWS CloudOps Engineer Associate'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyz_none');
    await tester.pump(const Duration(milliseconds: 300));
    final resetBtn = find.text('Reset Filters');
    expect(resetBtn, findsOneWidget);
    await tester.ensureVisible(resetBtn);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(resetBtn, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Rewards').last);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('My Rewards'), findsAtLeastNWidgets(1));
    expect(find.text('Total Reward Points'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets('ReferEarnScreen, ProgramRulesScreen and RedeemPointsScreen render cleanly at 360x640',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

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
        home: const ProgramRulesScreen(),
      ),
    );
    expect(find.text('Reward Program Guide'), findsOneWidget);
    expect(find.text('Earn Points From Academic Performance'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Official Global Certification Partners'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Official Global Certification Partners'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Global Certifications Points Chart'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Global Certifications Points Chart'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const RedeemPointsScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Claim Certificates'), findsOneWidget);
    expect(find.text('Your Points Balance: 120 Points'), findsOneWidget);
  });
}
