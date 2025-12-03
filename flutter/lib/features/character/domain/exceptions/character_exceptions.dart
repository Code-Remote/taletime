import 'package:taletime/core/exceptions/app_exception.dart';

/// Base exception for Character feature
///
/// Uses sealed classes for exhaustive pattern matching.
/// Extends AppException (core base exception).
sealed class CharacterException extends AppException {
  CharacterException({required super.message});
}

/// Exception thrown when Character is not found
class CharacterExceptionNotFound extends CharacterException {
  CharacterExceptionNotFound()
      : super(message: 'Character not found');
}

/// Exception thrown when Character save fails
class CharacterExceptionSaveFailed extends CharacterException {
  CharacterExceptionSaveFailed()
      : super(message: 'Failed to save character');
}

/// Exception thrown when Character delete fails
class CharacterExceptionDeleteFailed extends CharacterException {
  CharacterExceptionDeleteFailed()
      : super(message: 'Failed to delete character');
}

/// Exception thrown when Character generation fails
class CharacterExceptionGenerationFailed extends CharacterException {
  CharacterExceptionGenerationFailed()
      : super(message: 'Failed to generate character');
}

/// Exception thrown when Character data load fails
class CharacterExceptionDataLoadFailed extends CharacterException {
  CharacterExceptionDataLoadFailed()
      : super(message: 'Failed to load character data');
}

/// Exception thrown when Character image generation fails
class CharacterExceptionImageGenerationFailed extends CharacterException {
  CharacterExceptionImageGenerationFailed({String? message})
      : super(message: message ?? 'Failed to generate character image');
}
