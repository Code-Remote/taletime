import 'package:taletime/core/exceptions/app_exception.dart';

sealed class ForgotPasswordEvent {
  const ForgotPasswordEvent();
}

class ForgotPasswordErrorEvent extends ForgotPasswordEvent {
  const ForgotPasswordErrorEvent(this.exception);

  final AppException exception;
}

class ForgotPasswordCheckMailEvent extends ForgotPasswordEvent {
  const ForgotPasswordCheckMailEvent();
}
