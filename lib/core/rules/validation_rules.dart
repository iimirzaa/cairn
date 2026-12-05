/// Pure Dart. No Flutter imports.
class ValidationRules {
  static const int maxNameLength = 30;

  /// Length of the one-time codes the backend sends. Change it here only.
  static const int otpLength = 6;

  static String? required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  /// Person name: letters, spaces, and . ' - only. No numbers. Max 30 chars.
  static String? personName(String? v, {String label = 'Full name'}) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return '$label is required';
    if (RegExp(r'\d').hasMatch(value)) return '$label cannot contain numbers';
    if (!RegExp(r"^[\p{L} .'-]+$", unicode: true).hasMatch(value)) {
      return '$label contains invalid characters';
    }
    if (value.length > maxNameLength) {
      return '$label must be $maxNameLength characters or less';
    }
    return null;
  }

  /// Company name: same as above, but also allows & and , (e.g. "Smith & Sons, Ltd").
  static String? companyName(String? v, {String label = 'Company name'}) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return '$label is required';
    if (RegExp(r'\d').hasMatch(value)) return '$label cannot contain numbers';
    if (!RegExp(r"^[\p{L} .,&'-]+$", unicode: true).hasMatch(value)) {
      return '$label contains invalid characters';
    }
    if (value.length > maxNameLength) {
      return '$label must be $maxNameLength characters or less';
    }
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email';
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone number is required';
    final digits = v.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 ? null : 'Enter a valid phone number';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 12) return 'Use at least 12 characters';
    if (!RegExp(r'\d').hasMatch(v)) return 'Include at least one number';
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(v)) {
      return 'Include at least one symbol';
    }
    return null;
  }

  /// One-time verification code: digits only, exactly [otpLength] long.
  static String? otp(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Enter the verification code';
    final ok = RegExp('^\\d{$otpLength}\$').hasMatch(value);
    return ok ? null : 'Enter the $otpLength-digit code';
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Confirm your new password';
    return v == original ? null : 'Passwords do not match';
  }
}
