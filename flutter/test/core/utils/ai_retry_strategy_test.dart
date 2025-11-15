import 'package:flutter_test/flutter_test.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/ai_retry_strategy.dart';

void main() {
  group('AIRetryStrategy', () {
    group('executeWithRetry', () {
      test('should return result on first successful attempt', () async {
        // Arrange
        int callCount = 0;
        Future<String> operation() async {
          callCount++;
          return 'success';
        }

        // Act
        final result = await AIRetryStrategy.executeWithRetry(operation);

        // Assert
        expect(result, equals('success'));
        expect(callCount, equals(1));
      });

      test('should retry on failure and succeed on second attempt', () async {
        // Arrange
        int callCount = 0;
        Future<String> operation() async {
          callCount++;
          if (callCount < 2) {
            throw Exception('Network error');
          }
          return 'success';
        }

        // Act
        final result = await AIRetryStrategy.executeWithRetry(operation);

        // Assert
        expect(result, equals('success'));
        expect(callCount, equals(2));
      });

      test('should retry on failure and succeed on third attempt', () async {
        // Arrange
        int callCount = 0;
        Future<String> operation() async {
          callCount++;
          if (callCount < 3) {
            throw Exception('Network error');
          }
          return 'success';
        }

        // Act
        final result = await AIRetryStrategy.executeWithRetry(operation);

        // Assert
        expect(result, equals('success'));
        expect(callCount, equals(3));
      });

      test('should throw AppException after max retries exceeded', () async {
        // Arrange
        int callCount = 0;
        Future<String> operation() async {
          callCount++;
          throw Exception('Network error');
        }

        // Act & Assert
        try {
          await AIRetryStrategy.executeWithRetry(operation);
          fail('Should have thrown AppException');
        } catch (e) {
          expect(e, isA<AppException>());
        }

        // Should have attempted maxRetries times
        expect(callCount, equals(AIRetryStrategy.maxRetries));
      });

      test('should respect custom max retries', () async {
        // Arrange
        int callCount = 0;
        const customMaxRetries = 5;
        Future<String> operation() async {
          callCount++;
          throw Exception('Network error');
        }

        // Act & Assert
        try {
          await AIRetryStrategy.executeWithRetry(
            operation,
            customMaxRetries: customMaxRetries,
          );
          fail('Should have thrown AppException');
        } catch (e) {
          expect(e, isA<AppException>());
        }

        // Should have attempted customMaxRetries times
        expect(callCount, equals(customMaxRetries));
      });

      test('should use exponential backoff for delays', () async {
        // Arrange
        int callCount = 0;
        final delayTimes = <Duration>[];
        final startTime = DateTime.now();

        Future<String> operation() async {
          callCount++;
          if (callCount > 1) {
            final elapsed = DateTime.now().difference(startTime);
            delayTimes.add(elapsed);
          }
          if (callCount < 3) {
            throw Exception('Network error');
          }
          return 'success';
        }

        // Act
        await AIRetryStrategy.executeWithRetry(operation);

        // Assert
        expect(callCount, equals(3));
        // Should have 2 delays (after 1st and 2nd attempts)
        expect(delayTimes.length, equals(2));

        // With exponential backoff:
        // First retry delay: ~2 seconds (baseDelay * 1)
        // Second retry delay: ~4 seconds cumulative (baseDelay * 2)
        // Allow some tolerance for timing precision
        if (AIRetryStrategy.useExponentialBackoff) {
          expect(delayTimes[0].inMilliseconds, greaterThan(1500)); // ~2s
          expect(delayTimes[1].inMilliseconds, greaterThan(3500)); // ~4s
        }
      });

      test('should preserve exception message in AppException', () async {
        // Arrange
        const errorMessage = 'Custom error message';
        Future<String> operation() async {
          throw Exception(errorMessage);
        }

        // Act & Assert
        try {
          await AIRetryStrategy.executeWithRetry(operation);
          fail('Should have thrown AppException');
        } catch (e) {
          expect(e, isA<AppException>());
          final appException = e as AppException;
          expect(
            appException.message,
            contains('Operation failed after ${AIRetryStrategy.maxRetries} attempts'),
          );
        }
      });

      test('should handle different exception types', () async {
        // Arrange
        int callCount = 0;
        Future<String> operation() async {
          callCount++;
          if (callCount == 1) {
            throw FormatException('Bad format');
          } else if (callCount == 2) {
            throw StateError('Bad state');
          }
          return 'success';
        }

        // Act
        final result = await AIRetryStrategy.executeWithRetry(operation);

        // Assert
        expect(result, equals('success'));
        expect(callCount, equals(3));
      });

      test('should work with async operations returning different types', () async {
        // Arrange - Test with int
        Future<int> intOperation() async => 42;

        // Act
        final intResult = await AIRetryStrategy.executeWithRetry(intOperation);

        // Assert
        expect(intResult, equals(42));

        // Arrange - Test with List<String>
        Future<List<String>> listOperation() async => ['a', 'b', 'c'];

        // Act
        final listResult = await AIRetryStrategy.executeWithRetry(listOperation);

        // Assert
        expect(listResult, equals(['a', 'b', 'c']));
      });

      test('should respect custom retry delay', () async {
        // Arrange
        int callCount = 0;
        const customDelay = Duration(milliseconds: 100);
        final startTime = DateTime.now();

        Future<String> operation() async {
          callCount++;
          if (callCount < 2) {
            throw Exception('Error');
          }
          return 'success';
        }

        // Act
        await AIRetryStrategy.executeWithRetry(
          operation,
          customRetryDelay: customDelay,
        );

        final elapsed = DateTime.now().difference(startTime);

        // Assert
        expect(callCount, equals(2));
        // Should have delayed at least customDelay duration
        expect(elapsed.inMilliseconds, greaterThanOrEqualTo(customDelay.inMilliseconds));
      });
    });

    group('executeWithRetryResult', () {
      test('should work the same as executeWithRetry', () async {
        // Arrange
        int callCount = 0;
        Future<String> operation() async {
          callCount++;
          if (callCount < 2) {
            throw Exception('Network error');
          }
          return 'success';
        }

        // Act
        final result = await AIRetryStrategy.executeWithRetryResult(operation);

        // Assert
        expect(result, equals('success'));
        expect(callCount, equals(2));
      });

      test('should support custom parameters', () async {
        // Arrange
        int callCount = 0;
        Future<String> operation() async {
          callCount++;
          throw Exception('Error');
        }

        // Act & Assert
        try {
          await AIRetryStrategy.executeWithRetryResult(
            operation,
            customMaxRetries: 2,
          );
          fail('Should have thrown AppException');
        } catch (e) {
          expect(e, isA<AppException>());
        }

        expect(callCount, equals(2));
      });
    });

    group('real-world scenarios', () {
      test('should handle intermittent network failures', () async {
        // Arrange - Simulate 2 failures then success
        int callCount = 0;
        Future<Map<String, dynamic>> fetchData() async {
          callCount++;
          if (callCount <= 2) {
            throw Exception('Network timeout');
          }
          return {'data': 'value', 'status': 'success'};
        }

        // Act
        final result = await AIRetryStrategy.executeWithRetry(fetchData);

        // Assert
        expect(result, equals({'data': 'value', 'status': 'success'}));
        expect(callCount, equals(3));
      });

      test('should handle AI API rate limiting scenario', () async {
        // Arrange - Simulate rate limit then success
        int callCount = 0;
        Future<String> callAIAPI() async {
          callCount++;
          if (callCount == 1) {
            throw Exception('Rate limit exceeded');
          }
          return 'AI generated content';
        }

        // Act
        final result = await AIRetryStrategy.executeWithRetry(callAIAPI);

        // Assert
        expect(result, equals('AI generated content'));
        expect(callCount, equals(2));
      });

      test('should give up after persistent failures', () async {
        // Arrange - Simulate persistent service unavailability
        int callCount = 0;
        Future<String> callFailingService() async {
          callCount++;
          throw Exception('Service unavailable');
        }

        // Act & Assert
        try {
          await AIRetryStrategy.executeWithRetry(callFailingService);
          fail('Should have thrown AppException');
        } catch (e) {
          expect(e, isA<AppException>());
          final appException = e as AppException;
          expect(appException.message, contains('Operation failed after 3 attempts'));
        }

        expect(callCount, equals(3));
      });
    });
  });
}
