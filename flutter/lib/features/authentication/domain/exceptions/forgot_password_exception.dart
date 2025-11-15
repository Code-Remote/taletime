import 'package:taletime/core/exceptions/app_exception.dart';

sealed class ForgotPasswordException extends AppException {
  ForgotPasswordException({required super.message});
}

class ForgotPasswordExceptionNoUserFound extends ForgotPasswordException {
  ForgotPasswordExceptionNoUserFound() : super(message: 'No User Found with this email');
}
