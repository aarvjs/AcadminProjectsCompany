import 'package:flutter/material.dart';

/// Core color palette derived directly from the IPST Academy Rewards
/// reference screens.
class AppColors {
  AppColors._();

  // Brand Blues
  static const Color primary = Color(0xFF004AAD);
  static const Color primaryDark = Color(0xFF002E73);
  static const Color primaryDeep = Color(0xFF072B6B);
  static const Color primaryLight = Color(0xFF1565C0);

  // Text & Neutrals
  static const Color textPrimary = Color(0xFF0A1D42);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color border = Color(0xFFDCE4F0);
  static const Color divider = Color(0xFFE2E8F0);

  // Surfaces & Backgrounds
  static const Color background = Color(0xFFF5F8FD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoftBlue = Color(0xFFF0F5FF);
  static const Color surfaceSoftGreen = Color(0xFFF0FAF2);
  static const Color chipUnselected = Color(0xFFEEF3FA);

  // Accents
  static const Color gold = Color(0xFFFACC15);
  static const Color goldBadgeBg = Color(0xFFFEF3C7);
  static const Color goldBadgeText = Color(0xFF92400E);
  static const Color amber = Color(0xFFF59E0B);

  static const Color success = Color(0xFF16A34A);
  static const Color successDark = Color(0xFF15803D);
  static const Color error = Color(0xFFDC2626);
  static const Color orangeAccent = Color(0xFFEA580C);
  static const Color purpleAccent = Color(0xFF7C3AED);

  // Gradients used sparingly on hero cards / onboarding / header
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0052BA), Color(0xFF002C70)],
  );

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF004AAD), Color(0xFF003688)],
  );
}
