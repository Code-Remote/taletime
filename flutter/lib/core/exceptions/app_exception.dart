import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Base exception class for all application-specific exceptions.
///
/// AppException serves as the foundation for the application's error handling
/// hierarchy, providing a consistent interface for all custom exceptions.
/// This standardized approach enables uniform error handling, logging, and
/// user feedback across the entire application.
///
/// Key features:
/// - **Automatic stack trace capture**: Records where the exception was thrown
/// - **Required error messages**: Ensures all exceptions have descriptive text
/// - **Type-safe error handling**: Enables catching specific exception types
/// - **Consistent toString format**: Includes exception type in output
///
/// Design principles:
/// - All app exceptions must extend this class
/// - Messages should be developer-friendly (not user-facing)
/// - Stack traces aid in debugging and error tracking
/// - Runtime type information helps with error categorization
///
/// Usage patterns:
/// ```dart
/// // Creating a custom exception
/// class NetworkException extends AppException {
///   NetworkException({required String endpoint})
///     : super(message: 'Failed to connect to $endpoint');
/// }
///
/// // Throwing an exception
/// throw NetworkException(endpoint: 'api.example.com');
///
/// // Handling exceptions
/// try {
///   await someOperation();
/// } on NetworkException catch (e) {
///   logger.e('Network error', error: e, stackTrace: e.stackTrace);
/// } on AppException catch (e) {
///   logger.e('App error', error: e, stackTrace: e.stackTrace);
/// }
/// ```
///
/// Integration notes:
/// - Used with `Result<T, AppException>` for functional error handling
/// - Automatically sent to Sentry in production for monitoring
/// - Messages will be mapped to user-friendly text in the UI layer
/// - Subclasses should focus on specific error scenarios
///
/// The @visibleForTesting annotation on the message field ensures it's
/// primarily used for testing and debugging, not for display logic.
class AppException extends Equatable implements Exception {
  AppException({required this.message}) : stackTrace = StackTrace.current;

  final StackTrace stackTrace;

  @visibleForTesting
  @protected
  /// Use [toString] outside of this class to get a message with the exception type included.
  final String message;

  @override
  // ignore: no_runtimeType_toString, acceptable for exception handling where real type information is more important than performance.
  String toString() => '$runtimeType: $message';

  @override
  List<Object?> get props => [message];
}
