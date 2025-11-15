import 'package:taletime/core/exceptions/app_exception.dart';

/// Base exception for Deeplink feature
///
/// Uses sealed classes for exhaustive pattern matching.
/// Extends AppException (core base exception).
sealed class DeeplinkException extends AppException {
  DeeplinkException({required super.message});
}

/// Exception thrown when Deeplink is not found
class DeeplinkExceptionNotFound extends DeeplinkException {
  DeeplinkExceptionNotFound([String? message]) : super(message: message ?? 'Deeplink not found');
}

class DeeplinkExceptionInvalidArgs extends DeeplinkException {
  DeeplinkExceptionInvalidArgs(String deeplink) : super(message: 'Deeplink args invalid for $deeplink');
}

/// Exception thrown when user is already logged in with a different account
class DeeplinkExceptionAlreadyLoggedInDifferentAccount extends DeeplinkException {
  DeeplinkExceptionAlreadyLoggedInDifferentAccount({required this.currentEmail, required this.deeplinkEmail})
    : super(
        message: 'Already logged in with different account: $currentEmail (attempting to use link for $deeplinkEmail)',
      );

  final String currentEmail;
  final String deeplinkEmail;
}

/// Exception thrown when user is already logged in with the same account
class DeeplinkExceptionAlreadyLoggedInForAccount extends DeeplinkException {
  DeeplinkExceptionAlreadyLoggedInForAccount({required this.email})
    : super(message: 'Already logged in with account: $email');

  final String email;
}
