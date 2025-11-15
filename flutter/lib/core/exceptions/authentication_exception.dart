import 'package:taletime/core/exceptions/app_exception.dart';

sealed class AuthenticationException extends AppException {
  AuthenticationException({required super.message});
}

class UnauthenticatedException extends AuthenticationException {
  UnauthenticatedException() : super(message: 'Authentication required');
}

class AccessForbiddenException extends AuthenticationException {
  AccessForbiddenException() : super(message: 'Access forbidden');
}
