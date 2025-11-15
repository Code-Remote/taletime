/// Extension methods for nullable String objects providing common utility functions.
///
/// StringExtensions adds convenient helper methods to String? (nullable String)
/// for common validation and checking operations. These extensions simplify
/// null and empty string handling throughout the application.
///
/// Methods provided:
/// - **isNullOrEmpty**: Returns true if string is null or empty ("")
/// - **isNotNullOrEmpty**: Returns true if string has content
///
/// Key benefits:
/// - Reduces boilerplate null/empty checking code
/// - Provides readable, expressive syntax
/// - Handles both null and empty string cases
/// - Prevents common null reference errors
///
/// Usage examples:
/// ```dart
/// String? username = getUserInput();
///
/// // Instead of: if (username == null || username.isEmpty)
/// if (username.isNullOrEmpty) {
///   showError('Username is required');
/// }
///
/// // Instead of: if (username != null && username.isNotEmpty)
/// if (username.isNotNullOrEmpty) {
///   saveUsername(username!); // Safe to force-unwrap here
/// }
///
/// // Works in conditional expressions
/// final displayName = name.isNotNullOrEmpty ? name : 'Anonymous';
///
/// // Useful for validation
/// bool isValid = email.isNotNullOrEmpty &&
///                password.isNotNullOrEmpty;
/// ```
///
/// Design notes:
/// - Extension is on String? to handle null cases
/// - Methods are getters for cleaner syntax
/// - Covers the most common string validation pattern
/// - Complementary methods reduce cognitive load
extension StringExtensions on String? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;
  bool get isNotNullOrEmpty => !isNullOrEmpty;
}
