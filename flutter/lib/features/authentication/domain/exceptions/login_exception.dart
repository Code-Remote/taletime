import 'package:taletime/core/exceptions/app_exception.dart';

sealed class LoginException extends AppException {
  LoginException({required super.message});
}

class LoginExceptionInvalidCredentials extends LoginException {
  LoginExceptionInvalidCredentials({required super.message});
}
