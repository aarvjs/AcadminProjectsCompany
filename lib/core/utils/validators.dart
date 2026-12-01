/// Form field validators for login and student/referral registration flows.
class Validators {
  Validators._();

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? mobileOrEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your mobile number or email';
    }
    final trimmed = value.trim();
    final isEmail = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$').hasMatch(trimmed);
    final isPhone = RegExp(r'^\d{10}$').hasMatch(trimmed);
    if (!isEmail && !isPhone) {
      return 'Enter a valid 10-digit mobile number or email';
    }
    return null;
  }

  static String? mobileNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    if (!RegExp(r'^\d{10}$').hasMatch(value.trim())) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }
    if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$').hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != original) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? referralCodeOrLink(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Referral code or link is required';
    }
    if (value.trim().length < 5) {
      return 'Enter a valid referral code or link';
    }
    return null;
  }
}
