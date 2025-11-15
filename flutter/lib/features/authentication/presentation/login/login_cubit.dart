import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/authentication/presentation/login/login_event.dart';
import 'package:taletime/features/authentication/presentation/login/login_state.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class LoginCubit extends Cubit<LoginState> with BlocPresentationMixin<LoginState, LoginEvent> {
  LoginCubit({required AuthenticationRepository authenticationRepository})
    : _authenticationRepository = authenticationRepository,
      super(const LoginState());

  final AuthenticationRepository _authenticationRepository;

  Future<void> login({required String email, required String password}) async {
    safeEmit(state.copyWith(isLoading: true, exception: null));

    final result = await _authenticationRepository.login(email: email.trim(), password: password);
    result.when(
      success: (authState) {
        safeEmitPresentation(const LoginSuccessEvent());
      },
      failure: (exception) {
        Sentry.captureException(exception);
        safeEmitPresentation(LoginErrorEvent(exception: exception));
        safeEmit(state.copyWith(isLoading: false));
      },
    );
  }
}
