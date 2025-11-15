import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/authentication_exception.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/features/authentication/domain/exceptions/registration_exceptions.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';

part 'registration_state.dart';

part 'registration_event.dart';

class RegistrationCubit extends Cubit<RegistrationState>
    with BlocPresentationMixin<RegistrationState, RegistrationEvent> {
  /// Creates a registration cubit with required dependencies.
  ///
  /// All dependencies are injected to enable testing and maintain loose coupling.
  RegistrationCubit({required AuthenticationRepository authenticationRepository})
    : _authenticationRepository = authenticationRepository,
      super(const RegistrationState()) {
    _init();
  }

  final AuthenticationRepository _authenticationRepository;

  /// Initializes the cubit state.
  void _init() {
    // Any initialization logic can go here
  }

  /// Submits the registration with validated inputs.
  ///
  /// Validation should be performed at the UI layer before calling this method.
  /// This method only handles the business logic of registration.
  Future<void> submitRegistration({required String validatedEmail, required String validatedName}) async {
    // Start registration process
    safeEmit(state.copyWith(isLoading: true, hasError: false, clearErrorMessage: true));

    final result = await _authenticationRepository.register(email: validatedEmail, name: validatedName);


    if (result.isSuccess) {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(RegistrationEventSuccess());
    } else {
      if (result.exception is RegistrationExceptionEmailAlreadyExists) {
        safeEmit(state.copyWith(isLoading: false, hasError: true, exception: result.exception));
      } else {
        safeEmit(state.copyWith(isLoading: false, clearErrorMessage: true));
        safeEmitPresentation(RegistrationEventFailed(result.exception));
      }
    }
  }

  /// Clears any error state.
  void clearError() {
    safeEmit(state.copyWith(hasError: false, clearErrorMessage: true));
  }
}
