import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/ipst_logo.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../dashboard/screens/main_shell_screen.dart';
import 'referral_registration_screen.dart';
import 'signup_choice_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final repo = StudentRepository.instance;
    if (!repo.isFirebaseReady) {
      _showMessage('Firebase is not initialized in this environment.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await repo.signIn(
        email: _identifierController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      if (!repo.isEmailVerified) {
        await _showEmailVerificationDialog(repo);
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShellScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      _showMessage(_mapAuthError(e.code));
    } catch (e) {
      _showMessage('Unable to sign in: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _showEmailVerificationDialog(StudentRepository repo) async {
    final email = _identifierController.text.trim();
    final messenger = ScaffoldMessenger.of(context);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.mark_email_unread_rounded,
                color: AppColors.amber, size: 28),
            SizedBox(width: 10),
            Expanded(child: Text('Email Verification Pending')),
          ],
        ),
        content: Text(
          'Your email ($email) is not verified yet.\n\nPlease verify the link sent to your inbox, then tap "I Have Verified" to sign in.',
          style: AppTextStyles.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await repo.signOut();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await repo.resendVerificationEmail();
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Verification email sent! Please check your inbox.',
                    ),
                  ),
                );
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text('Unable to resend email: $e')),
                );
              }
            },
            child: const Text('Resend Mail'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final verified = await repo.verifyAndClaimReferral();
                if (!verified) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Email not verified yet. Please click the link in your inbox first.',
                      ),
                    ),
                  );
                  return;
                }
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const MainShellScreen()),
                  (route) => false,
                );
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text('Verification check failed: $e')),
                );
              }
            },
            child: const Text('I Have Verified'),
          ),
        ],
      ),
    );
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'user-disabled':
        return 'Your student account is inactive. Contact IPS(T) Academy administration.';
      case 'too-many-requests':
        return 'Too many login attempts. Please wait a moment and try again.';
      default:
        return 'Login failed ($code). Please verify your email and password.';
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _openForgotPasswordSheet() {
    final resetController = TextEditingController();
    final resetKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Form(
            key: resetKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Reset Password', style: AppTextStyles.titleLarge),
                const SizedBox(height: 6),
                const Text(
                  'Enter your registered email address to receive a password reset link.',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: resetController,
                  hintText: 'Registered Email Address',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Send Reset Link',
                  onPressed: () async {
                    if (!(resetKey.currentState?.validate() ?? false)) return;
                    final email = resetController.text.trim();
                    Navigator.of(sheetContext).pop();
                    try {
                      await StudentRepository.instance.sendPasswordReset(email);
                      _showMessage('Password reset email sent to $email.');
                    } catch (e) {
                      _showMessage('Could not send reset email: $e');
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 64,
                width: double.infinity,
                child: CustomPaint(
                  painter: _TopWavePainter(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const IpstLogo(darkOnLight: true, scale: 0.92),
                      const SizedBox(height: 18),
                      const Text(
                        'Student Login',
                        style: AppTextStyles.displayLarge,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Access your courses, rewards,\nattendance and more.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyLarge,
                      ),
                      const SizedBox(height: 24),
                      AppTextField(
                        controller: _identifierController,
                        hintText: 'Registered Email Address',
                        prefixIcon: Icons.person_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _passwordController,
                        hintText: 'Password',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        validator: Validators.password,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _openForgotPasswordSheet,
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      PrimaryButton(
                        label: 'Login',
                        icon: Icons.login_rounded,
                        isLoading: _isSubmitting,
                        onPressed: _handleLogin,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: const [
                          Expanded(child: Divider(color: AppColors.divider)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: AppColors.divider)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const SignupChoiceScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.person_add_alt_1_outlined,
                            color: AppColors.primary,
                          ),
                          label: const Text('Sign Up as New Student'),
                        ),
                      ),
                      const SizedBox(height: 22),
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const ReferralRegistrationScreen(),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.card_giftcard_rounded,
                                  color: AppColors.gold,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: RichText(
                                  text: const TextSpan(
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      height: 1.3,
                                    ),
                                    children: [
                                      TextSpan(text: 'Refer a Friend &\nGet '),
                                      TextSpan(
                                        text: '20 Reward Points',
                                        style: TextStyle(color: AppColors.gold),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white70,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0052BA), Color(0xFF003B91)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..lineTo(0, size.height * 0.7)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.95,
        size.width * 0.55,
        size.height * 0.45,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        0,
        size.width,
        size.height * 0.55,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);

    final accentPaint = Paint()
      ..color = const Color(0xFF3B82F6).withValues(alpha: 0.25);
    final accentPath = Path()
      ..moveTo(0, size.height * 0.4)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.1,
        size.width * 0.65,
        size.height * 0.55,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.8,
        size.width,
        size.height * 0.35,
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(accentPath, accentPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
