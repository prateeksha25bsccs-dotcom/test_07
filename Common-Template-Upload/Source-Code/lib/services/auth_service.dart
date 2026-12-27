import '../models/user_account.dart';

/// Validation and credential checks for local accounts.
class AuthService {
  static String? validateName(String name) {
    if (name.trim().length < 2) return 'Please enter your name (at least 2 characters).';
    return null;
  }

  static String? validateEmail(String email) {
    final RegExp emailRegex = RegExp(r'^[\w\.\-]+@[\w\.\-]+\.\w{2,}$');
    if (!emailRegex.hasMatch(email.trim().toLowerCase())) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validatePassword(String password) {
    if (password.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  static String? register({
    required String name,
    required String email,
    required String password,
    required List<UserAccount> existingAccounts,
  }) {
    final String? nameError = validateName(name);
    if (nameError != null) return nameError;
    final String? emailError = validateEmail(email);
    if (emailError != null) return emailError;
    final String? passwordError = validatePassword(password);
    if (passwordError != null) return passwordError;

    final String normalizedEmail = email.trim().toLowerCase();
    final bool duplicate = existingAccounts.any(
      (UserAccount account) => account.email == normalizedEmail,
    );
    if (duplicate) return 'An account with this email already exists. Please sign in.';
    return null;
  }

  static UserAccount? authenticate({
    required String email,
    required String password,
    required List<UserAccount> accounts,
  }) {
    final String normalizedEmail = email.trim().toLowerCase();
    for (final UserAccount account in accounts) {
      if (account.email == normalizedEmail && account.verifyPassword(password)) {
        return account;
      }
    }
    return null;
  }
}
