/// Simple input validation utilities
class InputValidator {
  /// Validates email format
  static String? validEmail(String? value) {
    if (value == null || value.isEmpty) {
      return "Email is required";
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return "Please enter a valid email";
    }
    return null;
  }

  /// Validates password (minimum 6 characters)
  static String? validPassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Password is required";
    }
    if (value.length < 6) {
      return "Password must be at least 6 characters";
    }
    return null;
  }

  /// Validates required field
  static String? required(String? value) {
    if (value == null || value.isEmpty) {
      return "This field is required";
    }
    return null;
  }

  /// Validates phone number
  static String? validPhone(String? value) {
    if (value == null || value.isEmpty) {
      return "Phone number is required";
    }
    // Basic phone validation - adjust regex as needed
    final phoneRegex = RegExp(r'^\+?[\d\s\-()]+$');
    if (!phoneRegex.hasMatch(value) || value.length < 10) {
      return "Please enter a valid phone number";
    }
    return null;
  }
}