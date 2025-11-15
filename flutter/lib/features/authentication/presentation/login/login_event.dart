import 'package:taletime/core/exceptions/app_exception.dart';

sealed class LoginEvent {
  const LoginEvent();
}

class LoginSuccessEvent extends LoginEvent {
  const LoginSuccessEvent();
}

class LoginErrorEvent extends LoginEvent {
  const LoginErrorEvent({required this.exception});
  final AppException exception;
}
