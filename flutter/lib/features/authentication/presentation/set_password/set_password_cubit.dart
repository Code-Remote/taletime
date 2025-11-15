import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/features/authentication/domain/exceptions/set_password_exception.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_event.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_params.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_state.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class SetPasswordCubit extends Cubit<SetPasswordState> with BlocPresentationMixin<SetPasswordState, SetPasswordEvent> {
  SetPasswordCubit({required AuthenticationRepository authenticationRepository, required SetPasswordParams params})
    : _authenticationRepository = authenticationRepository,
      super(
        SetPasswordState(
          email: params.email,
          token: params.token,
          name: params.firstName,
          isResetPassword: params.isResetPassword,
        ),
      );

  final AuthenticationRepository _authenticationRepository;

  /// Clear any exception in the state (called when user starts typing)
  void clearException() {
    if (state.exception != null) {
      safeEmit(state.copyWith(clearException: true));
    }
  }

  /// Submit the password form
  Future<void> submit({required String password, required String confirmPassword}) async {
    // Check if passwords match
    if (password != confirmPassword) {
      safeEmit(state.copyWith(exception: SetPasswordPasswordsDoNotMatchException()));
      return;
    }

    // Start loading
    safeEmit(state.copyWith(isSubmitting: true, clearException: true));

    final result = await _authenticationRepository.setupPassword(
      email: state.email,
      password: password,
      confirmPassword: confirmPassword,
      token: state.token,
    );

    result.when(
      success: (_) {
        // Emit success event for navigation
        safeEmitPresentation(const SetPasswordSuccessEvent());
      },
      failure: (exception) {
        Sentry.captureException(exception);
        switch(exception){
          case SetPasswordTokenInvalidException():
          case SetPasswordExceptionIncorrectEmail():
          case SetPasswordExceptionEmailNotFound():
            safeEmitPresentation(SetPasswordEventException(exception));
          default:
            safeEmit(state.copyWith(isSubmitting: false, exception: exception));
        }
      },
    );
  }
}
