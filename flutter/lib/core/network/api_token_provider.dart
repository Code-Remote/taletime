import 'package:rxdart/rxdart.dart';

/// Abstract interface for providing authentication tokens to API clients.
///
/// This interface follows the Interface Segregation Principle by focusing
/// solely on token provision. It allows any class that needs to provide
/// authentication tokens to implement this focused interface without
/// having to implement unrelated functionality.
///
/// Benefits of separation:
/// - Single responsibility: Only concerned with authentication tokens
/// - Easier to mock in tests
/// - Can have different implementations for different auth schemes
/// - Reduces coupling between API client and authentication logic
abstract class ApiTokenProvider {
  /// Retrieves the current authentication token if available.
  ///
  /// Returns the token string if the user is authenticated,
  /// or null if no valid authentication exists.
  ///
  /// The implementation should handle:
  /// - Token retrieval from secure storage
  /// - Token validation (optional)
  /// - Token refresh if expired (optional)
  Future<String?> getToken();

  ValueStream<bool> get observeIsTokenValid;
}
