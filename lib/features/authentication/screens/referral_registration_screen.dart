import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/primary_button.dart';
import 'login_screen.dart';

class ReferralRegistrationScreen extends StatefulWidget {
  final String? initialReferralCode;

  const ReferralRegistrationScreen({super.key, this.initialReferralCode});

  @override
  State<ReferralRegistrationScreen> createState() =>
      _ReferralRegistrationScreenState();
}

class _ReferralRegistrationScreenState
    extends State<ReferralRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _referralController = TextEditingController();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedProgram = AppData.registrationPrograms.last;
  bool _obscurePassword = true;
  bool _isCodeApplied = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialReferralCode != null &&
        widget.initialReferralCode!.isNotEmpty) {
      _referralController.text = widget.initialReferralCode!;
      _isCodeApplied = true;
    }
  }

  @override
  void dispose() {
    _referralController.dispose();
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _extractReferralCode(String raw) {
    final trimmed = raw.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.hasQuery && uri.queryParameters['ref'] != null) {
      return uri.queryParameters['ref']!.trim().toUpperCase();
    }
    if (trimmed.contains('/ref/')) {
      return trimmed.split('/ref/').last.split('?').first.trim().toUpperCase();
    }
    return trimmed.toUpperCase();
  }

  void _applyReferralPreview() {
    final error = Validators.referralCodeOrLink(_referralController.text);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      setState(() => _isCodeApplied = false);
      return;
    }
    setState(() => _isCodeApplied = true);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final repo = StudentRepository.instance;
    if (!repo.isFirebaseReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Firebase is not initialized in this environment.'),
        ),
      );
      return;
    }

    final code = _extractReferralCode(_referralController.text);
    setState(() => _isSubmitting = true);
    try {
      await repo.registerStudent(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _mobileController.text.trim(),
        password: _passwordController.text,
        program: _selectedProgram,
        referralCode: code,
      );
      if (!mounted) return;
      final registeredEmail = _emailController.text.trim();
      final messenger = ScaffoldMessenger.of(context);
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.card_giftcard_rounded,
                  color: AppColors.success, size: 28),
              SizedBox(width: 10),
              Expanded(child: Text('Verify Your Email')),
            ],
          ),
          content: Text(
            'Your referral code "$code" has been linked. A verification email has been sent to $registeredEmail.\n\nPlease verify your email from your inbox, then log in again to unlock your dashboard and referral reward.',
            style: AppTextStyles.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  await repo.resendVerificationEmail();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Verification email sent again! Check your inbox.',
                      ),
                    ),
                  );
                } catch (_) {}
              },
              child: const Text('Resend Mail'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await repo.signOut();
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text('Go to Login'),
            ),
          ],
        ),
      );
    } on FirebaseAuthException catch (e) {
      final msg = e.code == 'email-already-in-use'
          ? 'An account with this email already exists.'
          : (e.message ?? 'Registration failed.');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Registration failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const CurvedHeader(title: 'Register Through Referral'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSoftGreen,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFCDEBD3),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.card_giftcard_rounded,
                                color: AppColors.success,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Earn 20 Reward Points',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Credited after email verification & referral check.',
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Referral Code or Link',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _referralController,
                              validator: Validators.referralCodeOrLink,
                              onChanged: (_) {
                                if (_isCodeApplied) {
                                  setState(() => _isCodeApplied = false);
                                }
                              },
                              decoration: const InputDecoration(
                                hintText: 'e.g. RAHUL245 or referral link',
                                prefixIcon: Icon(
                                  Icons.link_rounded,
                                  color: AppColors.textSecondary,
                                  size: 21,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _applyReferralPreview,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(86, 52),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              child: const Text('Apply'),
                            ),
                          ),
                        ],
                      ),
                      if (_isCodeApplied) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSoftGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Code "${_extractReferralCode(_referralController.text)}" ready for backend verification.',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.successDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      const Text(
                        'Student Information',
                        style: AppTextStyles.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _nameController,
                        labelText: 'Full Name',
                        hintText: 'Enter student full name',
                        prefixIcon: Icons.person_outline_rounded,
                        validator: (v) =>
                            Validators.requiredField(v, label: 'Full name'),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _mobileController,
                        labelText: 'Mobile Number',
                        hintText: '10-digit mobile number',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: Validators.mobileNumber,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _emailController,
                        labelText: 'Email Address',
                        hintText: 'student@example.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 4, bottom: 6),
                            child: Text(
                              'Program',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          ListenableBuilder(
                            listenable: StudentRepository.instance,
                            builder: (context, _) {
                              final options =
                                  StudentRepository.instance.activeProgramLabels;
                              final currentVal = options.contains(_selectedProgram)
                                  ? _selectedProgram
                                  : options.first;
                              return DropdownButtonFormField<String>(
                                initialValue: currentVal,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.school_outlined,
                                    color: AppColors.textSecondary,
                                    size: 21,
                                  ),
                                ),
                                items: options
                                    .map(
                                      (p) => DropdownMenuItem(
                                        value: p,
                                        child: Text(
                                          p,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _selectedProgram = v);
                                  }
                                },
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _passwordController,
                        labelText: 'Create Password',
                        hintText: 'Minimum 6 characters',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        validator: Validators.password,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(
                                () => _obscurePassword = !_obscurePassword);
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                      PrimaryButton(
                        label: 'Complete Referral Sign Up',
                        icon: Icons.verified_user_outlined,
                        isLoading: _isSubmitting,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
