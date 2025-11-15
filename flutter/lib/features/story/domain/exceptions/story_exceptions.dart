import 'package:taletime/core/exceptions/app_exception.dart';

/// Base exception for Story feature
///
/// Uses sealed classes for exhaustive pattern matching.
/// Extends AppException (core base exception).
sealed class StoryException extends AppException {
  StoryException({required super.message});
}

/// Exception thrown when Story is not found
class StoryExceptionNotFound extends StoryException {
  StoryExceptionNotFound()
      : super(message: 'Story not found');
}
