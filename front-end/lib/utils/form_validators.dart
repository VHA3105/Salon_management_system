/// Form validation utilities for account editing
class FormValidators {
  /// Validate email format
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập email';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Email không hợp lệ';
    }

    return null;
  }

  /// Validate phone number (Vietnamese format)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập số điện thoại';
    }

    // Remove spaces and dashes
    final cleanNumber = value.replaceAll(RegExp(r'[\s-]'), '');

    // Vietnamese phone numbers: 10 digits starting with 0, or international format
    final phoneRegex = RegExp(r'^(0\d{9}|\+84\d{9,10})$');

    if (!phoneRegex.hasMatch(cleanNumber)) {
      return 'Số điện thoại không hợp lệ (10 chữ số)';
    }

    return null;
  }

  /// Validate name (not empty, reasonable length)
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập họ và tên';
    }

    if (value.length < 2) {
      return 'Họ và tên phải có ít nhất 2 ký tự';
    }

    if (value.length > 100) {
      return 'Họ và tên không được vượt quá 100 ký tự';
    }

    return null;
  }

  /// Validate address
  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập địa chỉ';
    }

    if (value.length < 5) {
      return 'Địa chỉ phải có ít nhất 5 ký tự';
    }

    return null;
  }

  /// Validate ID number (CCCD/CMND - 12 digits)
  static String? validateIdNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập số CCCD';
    }

    final idRegex = RegExp(r'^\d{12}$');

    if (!idRegex.hasMatch(value)) {
      return 'Số CCCD phải có 12 chữ số';
    }

    return null;
  }

  /// Validate bank name
  static String? validateBankName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập tên ngân hàng';
    }

    if (value.length < 2) {
      return 'Tên ngân hàng phải có ít nhất 2 ký tự';
    }

    return null;
  }

  /// Validate bank account number
  static String? validateBankAccount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập số tài khoản';
    }

    // Most bank accounts are 9-19 digits
    final accountRegex = RegExp(r'^\d{9,19}$');

    if (!accountRegex.hasMatch(value)) {
      return 'Số tài khoản phải là 9-19 chữ số';
    }

    return null;
  }

  /// Validate bank account holder name
  static String? validateAccountHolder(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập tên chủ tài khoản';
    }

    if (value.length < 2) {
      return 'Tên phải có ít nhất 2 ký tự';
    }

    return null;
  }

  /// Validate password strength
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }

    if (value.length < 8) {
      return 'Mật khẩu phải có ít nhất 8 ký tự';
    }

    final hasUppercase = value.contains(RegExp(r'[A-Z]'));
    final hasLowercase = value.contains(RegExp(r'[a-z]'));
    final hasDigits = value.contains(RegExp(r'[0-9]'));
    final hasSpecialChars = value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    if (!hasUppercase) {
      return 'Mật khẩu phải chứa ít nhất một chữ hoa';
    }

    if (!hasLowercase) {
      return 'Mật khẩu phải chứa ít nhất một chữ thường';
    }

    if (!hasDigits) {
      return 'Mật khẩu phải chứa ít nhất một chữ số';
    }

    if (!hasSpecialChars) {
      return 'Mật khẩu phải chứa ít nhất một ký tự đặc biệt';
    }

    return null;
  }

  /// Validate old password (non-empty)
  static String? validateOldPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mật khẩu hiện tại';
    }
    return null;
  }

  /// Validate password confirmation
  static String? validatePasswordConfirm(
    String? value,
    String newPassword,
  ) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng xác nhận mật khẩu';
    }

    if (value != newPassword) {
      return 'Mật khẩu xác nhận không khớp';
    }

    return null;
  }

  /// Check if password is strong (all requirements met)
  static bool isStrongPassword(String password) {
    final hasUppercase = password.contains(RegExp(r'[A-Z]'));
    final hasLowercase = password.contains(RegExp(r'[a-z]'));
    final hasDigits = password.contains(RegExp(r'[0-9]'));
    final hasSpecialChars =
        password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    return password.length >= 8 &&
        hasUppercase &&
        hasLowercase &&
        hasDigits &&
        hasSpecialChars;
  }

  /// Get password strength indicator (0-4)
  static int getPasswordStrength(String password) {
    if (password.isEmpty) return 0;

    int strength = 0;

    // Length check
    if (password.length >= 8) strength++;
    if (password.length >= 12) strength++;

    // Character variety
    if (password.contains(RegExp(r'[a-z]')) &&
        password.contains(RegExp(r'[A-Z]'))) {
      strength++;
    }

    if (password.contains(RegExp(r'[0-9]'))) strength++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength++;

    return strength > 4 ? 4 : strength;
  }
}
