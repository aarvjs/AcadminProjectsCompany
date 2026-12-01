import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:academy_rewards/core/theme/app_theme.dart';
import 'package:academy_rewards/features/dashboard/screens/main_shell_screen.dart';
import 'package:academy_rewards/main.dart';

void main() {
  testWidgets('Onboarding renders and navigates to Student Login',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AcademyRewardsApp());

    expect(find.text('IPST'), findsOneWidget);
    expect(find.text('Academy'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Student Login'), findsOneWidget);
    expect(find.text('Sign Up as New Student'), findsOneWidget);
  });

  testWidgets('MainShellScreen switches between Home, Courses, Rewards and Profile',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MainShellScreen(),
      ),
    );

    expect(find.text('Hello, Rahul Sharma'), findsOneWidget);
    expect(find.text('Student ID: IPST25001'), findsOneWidget);

    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('My Courses'), findsOneWidget);
    expect(find.text('CCNA (Networking)'), findsOneWidget);

    await tester.tap(find.text('Rewards'));
    await tester.pumpAndSettle();
    expect(find.text('My Rewards'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
  });
}
