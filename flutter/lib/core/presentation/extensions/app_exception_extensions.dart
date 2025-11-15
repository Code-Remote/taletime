import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/authentication_exception.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/exceptions/permission_exception.dart';
import 'package:taletime/core/exceptions/serialization_exception.dart';
import 'package:taletime/core/exceptions/storage_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/character/domain/exceptions/character_exceptions.dart';
import 'package:taletime/features/story/domain/exceptions/story_exceptions.dart';
import 'package:taletime/features/user/domain/exceptions/user_exceptions.dart';

/// Extension for converting AppExceptions to user-friendly, age-appropriate messages
///
/// Provides child-friendly error messages that vary based on age group:
/// - Ages 3-5: Simple, reassuring language with emojis
/// - Ages 6-8: Clear, helpful explanations
/// - Ages 9-12: More detailed, informative messages
extension AppExceptionErrorMessage on AppException {
  /// Get a short error title for the exception
  String getErrorTitle({
    String? Function(AppException)? customErrorHandler,
    AgeGroup? ageGroup,
  }) {
    if (customErrorHandler != null) {
      final custom = customErrorHandler(this);
      if (custom != null) return custom;
    }

    final age = ageGroup ?? AgeGroup.middle;

    // Network exceptions
    if (this is NoInternetConnectionException) {
      return _getAgeAppropriateTitle(
        age,
        young: 'Oops! No Internet',
        middle: 'No Internet Connection',
        older: 'Connection Lost',
      );
    }
    if (this is ConnectionTimeoutException || this is ServerUnreachableException) {
      return _getAgeAppropriateTitle(
        age,
        young: 'Taking Too Long',
        middle: 'Connection Problem',
        older: 'Connection Timeout',
      );
    }
    if (this is NetworkException) {
      return _getAgeAppropriateTitle(
        age,
        young: 'Something Went Wrong',
        middle: 'Network Problem',
        older: 'Network Error',
      );
    }

    // Character exceptions
    if (this is CharacterExceptionGenerationFailed) {
      return _getAgeAppropriateTitle(
        age,
        young: 'Oh No!',
        middle: 'Character Creation Failed',
        older: 'Generation Error',
      );
    }
    if (this is CharacterException) {
      return _getAgeAppropriateTitle(
        age,
        young: 'Character Problem',
        middle: 'Character Error',
        older: 'Character Issue',
      );
    }

    // Story exceptions
    if (this is StoryException) {
      return _getAgeAppropriateTitle(
        age,
        young: 'Story Problem',
        middle: 'Story Error',
        older: 'Story Issue',
      );
    }

    // Storage exceptions
    if (this is StorageException) {
      return _getAgeAppropriateTitle(
        age,
        young: 'Save Problem',
        middle: 'Storage Error',
        older: 'Storage Issue',
      );
    }

    // Default
    return _getAgeAppropriateTitle(
      age,
      young: 'Oops!',
      middle: 'Something Went Wrong',
      older: 'Error Occurred',
    );
  }

  /// Get a longer error description with helpful guidance
  String getErrorDescription({
    String? Function(AppException)? customErrorHandler,
    AgeGroup? ageGroup,
  }) {
    if (customErrorHandler != null) {
      final custom = customErrorHandler(this);
      if (custom != null) return custom;
    }

    final age = ageGroup ?? AgeGroup.middle;

    // Network exceptions
    if (this is NoInternetConnectionException) {
      return _getAgeAppropriateDescription(
        age,
        young: 'We need internet to make your story. Ask a grown-up to check the WiFi.',
        middle: 'Please check your internet connection and try again.',
        older: 'Your device is not connected to the internet. Please verify your network settings.',
      );
    }
    if (this is ConnectionTimeoutException) {
      return _getAgeAppropriateDescription(
        age,
        young: 'It\'s taking a really long time. Let\'s try again!',
        middle: 'The connection is taking too long. Please try again.',
        older: 'The request timed out. Your connection may be slow or unstable.',
      );
    }
    if (this is ServerUnreachableException) {
      return _getAgeAppropriateDescription(
        age,
        young: 'We can\'t reach our magic story maker right now. Try again soon!',
        middle: 'Unable to connect to the story server. Please try again in a moment.',
        older: 'The server is currently unreachable. Please check your connection or try again later.',
      );
    }
    if (this is NetworkException) {
      return _getAgeAppropriateDescription(
        age,
        young: 'Something went wrong with the connection. Let\'s try again!',
        middle: 'A network problem occurred. Please check your connection.',
        older: 'A network error prevented the request from completing.',
      );
    }

    // Character exceptions
    if (this is CharacterExceptionGenerationFailed) {
      return _getAgeAppropriateDescription(
        age,
        young: 'We couldn\'t create your character. Want to try again?',
        middle: 'Failed to generate your character. Please try creating again.',
        older: 'Character generation failed. Check your connection and try again.',
      );
    }
    if (this is CharacterExceptionSaveFailed) {
      return _getAgeAppropriateDescription(
        age,
        young: 'We couldn\'t save your character. Let\'s try again!',
        middle: 'Failed to save your character. Please try again.',
        older: 'Unable to save character data. Please try again.',
      );
    }
    if (this is CharacterExceptionNotFound) {
      return _getAgeAppropriateDescription(
        age,
        young: 'We can\'t find that character. Let\'s pick a different one!',
        middle: 'Character not found. Please select another character.',
        older: 'The selected character could not be found.',
      );
    }
    if (this is CharacterException) {
      return _getAgeAppropriateDescription(
        age,
        young: 'Something went wrong with your character. Want to try again?',
        middle: 'A problem occurred with the character. Please try again.',
        older: 'A character-related error occurred. Please try again.',
      );
    }

    // Story exceptions
    if (this is StoryExceptionNotFound) {
      return _getAgeAppropriateDescription(
        age,
        young: 'We can\'t find that story. Let\'s pick a different one!',
        middle: 'Story not found. Please select another story.',
        older: 'The requested story could not be found.',
      );
    }
    if (this is StoryException) {
      return _getAgeAppropriateDescription(
        age,
        young: 'Something went wrong with your story. Let\'s try again!',
        middle: 'A problem occurred with the story. Please try again.',
        older: 'A story-related error occurred. Please try again.',
      );
    }

    // Storage exceptions
    if (this is StorageException) {
      return _getAgeAppropriateDescription(
        age,
        young: 'We couldn\'t save that. Let\'s try again!',
        middle: 'Failed to save. Please try again.',
        older: 'Storage operation failed. Please try again.',
      );
    }

    // Default fallback
    return _getAgeAppropriateDescription(
      age,
      young: 'Something didn\'t work. Let\'s try again!',
      middle: 'An error occurred. Please try again.',
      older: 'An unexpected error occurred. Please try again.',
    );
  }

  /// Get a combined error message (for backwards compatibility)
  String getErrorMessage({
    String? Function(AppException)? customErrorHandler,
    AgeGroup? ageGroup,
  }) {
    return getErrorDescription(
      customErrorHandler: customErrorHandler,
      ageGroup: ageGroup,
    );
  }

  /// Get an emoji to represent the error type
  String getErrorEmoji() {
    if (this is NoInternetConnectionException) return '📡';
    if (this is NetworkException) return '🌐';
    if (this is CharacterExceptionGenerationFailed) return '🎨';
    if (this is CharacterException) return '👤';
    if (this is StoryException) return '📖';
    if (this is StorageException) return '💾';
    return '⚠️';
  }

  /// Helper to get age-appropriate title
  String _getAgeAppropriateTitle(
    AgeGroup age, {
    required String young,
    required String middle,
    required String older,
  }) {
    switch (age) {
      case AgeGroup.young:
        return young;
      case AgeGroup.middle:
        return middle;
      case AgeGroup.older:
        return older;
    }
  }

  /// Helper to get age-appropriate description
  String _getAgeAppropriateDescription(
    AgeGroup age, {
    required String young,
    required String middle,
    required String older,
  }) {
    switch (age) {
      case AgeGroup.young:
        return young;
      case AgeGroup.middle:
        return middle;
      case AgeGroup.older:
        return older;
    }
  }
}
