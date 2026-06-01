class Validators {
  /// Validates that full name is not empty
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    return null;
  }

  /// Validates that email follows user@gmail.com pattern, allowing only letters,
  /// numbers, dots, and underscores before the domain
  static String? validateGmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }
    final trimmedValue = value.trim();
    if (trimmedValue == 'admin@hearingai.com') {
      return null; // Admin credential bypasses Gmail domain requirement
    }
    // Pattern: letters, numbers, dot, underscore allowed before @gmail.com
    final gmailRegex = RegExp(r'^[a-zA-Z0-9._]+@gmail\.com$');
    if (!gmailRegex.hasMatch(trimmedValue)) {
      return 'Please enter a valid Gmail address (e.g. sara.khan@gmail.com)';
    }
    return null;
  }

  /// Validates signup password strictly:
  /// - Minimum 8 characters
  /// - At least one uppercase letter
  /// - At least one lowercase letter
  /// - At least one number
  /// - At least one special character (@#$%&*!?)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    final hasLength = value.length >= 8;
    final hasUppercase = value.contains(RegExp(r'[A-Z]'));
    final hasLowercase = value.contains(RegExp(r'[a-z]'));
    final hasNumber = value.contains(RegExp(r'[0-9]'));
    final hasSpecial = value.contains(RegExp(r'[@#$%&*!?]'));

    if (!hasLength || !hasUppercase || !hasLowercase || !hasNumber || !hasSpecial) {
      return 'Password must be at least 8 characters and include uppercase, lowercase, number, and special character.';
    }
    return null;
  }

  /// Validates that password is not empty for login
  static String? validateRequiredPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    return null;
  }
}
