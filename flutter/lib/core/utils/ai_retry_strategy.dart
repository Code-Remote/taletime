import 'package:taletime/core/exceptions/app_exception.dart';

/// Strategy for retrying AI operations that may fail due to network or API issues
///
/// This utility implements exponential backoff retry logic to handle transient
/// failures gracefully and improve overall reliability of AI-powered features.
class AIRetryStrategy {
  /// Maximum number of retry attempts before giving up
  static const int maxRetries = 3;

  /// Base delay duration between retries
  static const Duration baseRetryDelay = Duration(seconds: 2);

  /// Whether to use exponential backoff (delay increases with each retry)
  static const bool useExponentialBackoff = true;

  /// Execute an operation with automatic retry logic
  ///
  /// Attempts the provided [operation] up to [maxRetries] times,
  /// with increasing delays between attempts if [useExponentialBackoff] is true.
  ///
  /// Example:
  /// ```dart
  /// final result = await AIRetryStrategy.executeWithRetry(
  ///   () => _generateStoryContent(...),
  /// );
  /// ```
  ///
  /// Throws [AppException] if all retry attempts fail.
  static Future<T> executeWithRetry<T>(
    Future<T> Function() operation, {
    int? customMaxRetries,
    Duration? customRetryDelay,
  }) async {
    final maxAttempts = customMaxRetries ?? maxRetries;
    final retryDelay = customRetryDelay ?? baseRetryDelay;
    int attempts = 0;

    while (attempts < maxAttempts) {
      try {
        return await operation();
      } catch (e) {
        attempts++;

        // If this was the last attempt, throw the error
        if (attempts >= maxAttempts) {
          throw AppException(
            message: 'Operation failed after $maxAttempts attempts: ${e.toString()}',
          );
        }

        // Calculate delay with exponential backoff if enabled
        final delay = useExponentialBackoff
            ? retryDelay * attempts
            : retryDelay;

        // Log the retry attempt (in production, use proper logging)
        print('AI operation failed (attempt $attempts/$maxAttempts), retrying in ${delay.inSeconds}s... Error: $e');

        // Wait before retrying
        await Future.delayed(delay);
      }
    }

    // This should never be reached due to the throw in the loop,
    // but included for type safety
    throw AppException(
      message: 'Unexpected error in retry logic',
    );
  }

  /// Execute an operation with retry logic that returns a Result type
  ///
  /// This is a convenience method for operations that already return
  /// Result<T, AppException> to avoid double-wrapping errors.
  ///
  /// Example:
  /// ```dart
  /// final result = await AIRetryStrategy.executeWithRetryResult(
  ///   () => _textModel.generateContent(...),
  /// );
  /// ```
  static Future<T> executeWithRetryResult<T>(
    Future<T> Function() operation, {
    int? customMaxRetries,
    Duration? customRetryDelay,
  }) async {
    return executeWithRetry(
      operation,
      customMaxRetries: customMaxRetries,
      customRetryDelay: customRetryDelay,
    );
  }
}
