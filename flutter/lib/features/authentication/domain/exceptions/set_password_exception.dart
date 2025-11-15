import 'package:taletime/core/exceptions/app_exception.dart';

sealed class SetPasswordException extends AppException {
  SetPasswordException({required super.message});
}

class SetPasswordExceptionIncorrectEmail extends SetPasswordException {
  SetPasswordExceptionIncorrectEmail() : super(message: 'The email field must be a valid email address');
}

class SetPasswordInvalidArgumentsException extends SetPasswordException {
  SetPasswordInvalidArgumentsException({required super.message});
}

class SetPasswordPasswordsDoNotMatchException extends SetPasswordException {
  SetPasswordPasswordsDoNotMatchException() : super(message: 'Passwords do not match');
}

class SetPasswordTokenExpiredException extends SetPasswordException {
  SetPasswordTokenExpiredException() : super(message: 'Token has expired');
}

class SetPasswordTokenInvalidException extends SetPasswordException {
  SetPasswordTokenInvalidException() : super(message: 'Token is invalid');
}

class SetPasswordExceptionEmailNotFound extends SetPasswordException {
  SetPasswordExceptionEmailNotFound() : super(message: 'User not found for email');
}

class SetPasswordUnknownException extends SetPasswordException {
  SetPasswordUnknownException([String? details]) : super(message: 'Unknown error occurred${details != null ? ": $details" : ""}');
}
