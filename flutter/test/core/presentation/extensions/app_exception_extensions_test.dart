import 'package:flutter_test/flutter_test.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/exceptions/storage_exception.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/character/domain/exceptions/character_exceptions.dart';
import 'package:taletime/features/story/domain/exceptions/story_exceptions.dart';

void main() {
  group('AppExceptionErrorMessage Extension', () {
    group('getErrorTitle', () {
      test('should return age-appropriate title for NoInternetConnectionException', () {
        final exception = NoInternetConnectionException();

        expect(
          exception.getErrorTitle(ageGroup: AgeGroup.young),
          'Oops! No Internet',
        );
        expect(
          exception.getErrorTitle(ageGroup: AgeGroup.middle),
          'No Internet Connection',
        );
        expect(
          exception.getErrorTitle(ageGroup: AgeGroup.older),
          'Connection Lost',
        );
      });

      test('should return age-appropriate title for CharacterExceptionGenerationFailed', () {
        final exception = CharacterExceptionGenerationFailed();

        expect(
          exception.getErrorTitle(ageGroup: AgeGroup.young),
          'Oh No!',
        );
        expect(
          exception.getErrorTitle(ageGroup: AgeGroup.middle),
          'Character Creation Failed',
        );
        expect(
          exception.getErrorTitle(ageGroup: AgeGroup.older),
          'Generation Error',
        );
      });

      test('should return age-appropriate title for ConnectionTimeoutException', () {
        final exception = ConnectionTimeoutException();

        expect(
          exception.getErrorTitle(ageGroup: AgeGroup.young),
          'Taking Too Long',
        );
        expect(
          exception.getErrorTitle(ageGroup: AgeGroup.middle),
          'Connection Problem',
        );
        expect(
          exception.getErrorTitle(ageGroup: AgeGroup.older),
          'Connection Timeout',
        );
      });

      test('should default to middle age group when no ageGroup provided', () {
        final exception = NoInternetConnectionException();

        expect(
          exception.getErrorTitle(),
          'No Internet Connection',
        );
      });
    });

    group('getErrorDescription', () {
      test('should return age-appropriate description for NoInternetConnectionException', () {
        final exception = NoInternetConnectionException();

        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.young),
          'We need internet to make your story. Ask a grown-up to check the WiFi.',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.middle),
          'Please check your internet connection and try again.',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.older),
          'Your device is not connected to the internet. Please verify your network settings.',
        );
      });

      test('should return age-appropriate description for CharacterExceptionGenerationFailed', () {
        final exception = CharacterExceptionGenerationFailed();

        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.young),
          'We couldn\'t create your character. Want to try again?',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.middle),
          'Failed to generate your character. Please try creating again.',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.older),
          'Character generation failed. Check your connection and try again.',
        );
      });

      test('should return age-appropriate description for StoryExceptionNotFound', () {
        final exception = StoryExceptionNotFound();

        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.young),
          'We can\'t find that story. Let\'s pick a different one!',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.middle),
          'Story not found. Please select another story.',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.older),
          'The requested story could not be found.',
        );
      });

      test('should return age-appropriate description for ConnectionTimeoutException', () {
        final exception = ConnectionTimeoutException();

        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.young),
          'It\'s taking a really long time. Let\'s try again!',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.middle),
          'The connection is taking too long. Please try again.',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.older),
          'The request timed out. Your connection may be slow or unstable.',
        );
      });

      test('should return age-appropriate description for CharacterExceptionSaveFailed', () {
        final exception = CharacterExceptionSaveFailed();

        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.young),
          'We couldn\'t save your character. Let\'s try again!',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.middle),
          'Failed to save your character. Please try again.',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.older),
          'Unable to save character data. Please try again.',
        );
      });

      test('should return age-appropriate description for StorageException', () {
        final exception = StorageException('Test storage error');

        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.young),
          'We couldn\'t save that. Let\'s try again!',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.middle),
          'Failed to save. Please try again.',
        );
        expect(
          exception.getErrorDescription(ageGroup: AgeGroup.older),
          'Storage operation failed. Please try again.',
        );
      });

      test('should default to middle age group when no ageGroup provided', () {
        final exception = NoInternetConnectionException();

        expect(
          exception.getErrorDescription(),
          'Please check your internet connection and try again.',
        );
      });
    });

    group('getErrorMessage', () {
      test('should return same as getErrorDescription for backwards compatibility', () {
        final exception = NoInternetConnectionException();

        expect(
          exception.getErrorMessage(ageGroup: AgeGroup.young),
          exception.getErrorDescription(ageGroup: AgeGroup.young),
        );
        expect(
          exception.getErrorMessage(ageGroup: AgeGroup.middle),
          exception.getErrorDescription(ageGroup: AgeGroup.middle),
        );
        expect(
          exception.getErrorMessage(ageGroup: AgeGroup.older),
          exception.getErrorDescription(ageGroup: AgeGroup.older),
        );
      });
    });

    group('getErrorEmoji', () {
      test('should return correct emoji for different exception types', () {
        expect(NoInternetConnectionException().getErrorEmoji(), '📡');
        expect(ConnectionTimeoutException().getErrorEmoji(), '🌐');
        expect(CharacterExceptionGenerationFailed().getErrorEmoji(), '🎨');
        expect(CharacterExceptionNotFound().getErrorEmoji(), '👤');
        expect(StoryExceptionNotFound().getErrorEmoji(), '📖');
        expect(StorageException('test').getErrorEmoji(), '💾');
      });
    });

    group('Custom error handler', () {
      test('should use custom error handler when provided', () {
        final exception = NoInternetConnectionException();

        final customTitle = exception.getErrorTitle(
          customErrorHandler: (e) => 'Custom Title',
          ageGroup: AgeGroup.young,
        );

        expect(customTitle, 'Custom Title');
      });

      test('should use custom error description when handler provided', () {
        final exception = NoInternetConnectionException();

        final customDescription = exception.getErrorDescription(
          customErrorHandler: (e) => 'Custom Description',
          ageGroup: AgeGroup.young,
        );

        expect(customDescription, 'Custom Description');
      });

      test('should fall back to default if custom handler returns null', () {
        final exception = NoInternetConnectionException();

        final title = exception.getErrorTitle(
          customErrorHandler: (e) => null,
          ageGroup: AgeGroup.young,
        );

        expect(title, 'Oops! No Internet');
      });
    });
  });
}
