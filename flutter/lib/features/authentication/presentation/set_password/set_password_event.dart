import 'package:taletime/core/exceptions/app_exception.dart';

/// Events emitted by [SetPasswordCubit] to communicate with the presentation layer.
///
/// These events are used with [BlocPresentationListener] to handle navigation
/// and user feedback without coupling business logic to the UI.
abstract class SetPasswordEvent {
  const SetPasswordEvent();
}

/// Emitted when the password has been successfully set and the user is logged in.
class SetPasswordSuccessEvent extends SetPasswordEvent {
  const SetPasswordSuccessEvent();
}

/// Emitted when an error occurs during password setup.
class SetPasswordEventException extends SetPasswordEvent {
  const SetPasswordEventException(this.exception);

  final AppException exception;
}
