import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/authentication/presentation/forgot_password/forgot_password_event.dart';
import 'package:taletime/features/authentication/presentation/forgot_password/forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState>
    with BlocPresentationMixin<ForgotPasswordState, ForgotPasswordEvent> {
  ForgotPasswordCubit({required AuthenticationRepository authenticationRepository})
    : _authenticationRepository = authenticationRepository,
      super(const ForgotPasswordState(isLoading: false));

  final AuthenticationRepository _authenticationRepository;

  Future<void> resetPassword(String email) async {
    safeEmit(const ForgotPasswordState(isLoading: true));
    final result = await _authenticationRepository.forgotPassword(email: email);
    if (result.isSuccess) {
      safeEmitPresentation(const ForgotPasswordCheckMailEvent());
    } else {
      safeEmit(const ForgotPasswordState(isLoading: false));
      safeEmitPresentation(ForgotPasswordErrorEvent(result.exception));
    }
  }
}
