import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/features/onboarding/domain/repositories/onboarding_repository.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

/// Cubit responsible for managing onboarding state and business logic.
///
/// This cubit handles checking and updating the onboarding status,
/// coordinating with the domain layer through the repository pattern,
/// and managing presentation state effectively. It follows clean architecture
/// principles by keeping the presentation layer focused on state management
/// while delegating business logic to the domain layer.
class OnboardingCubit extends Cubit<OnboardingState>
    with BlocPresentationMixin<OnboardingState, OnboardingEvent> {
  /// Creates an onboarding cubit with required dependencies.
  ///
  /// All dependencies are injected to enable testing and maintain loose coupling.
  OnboardingCubit({
    required OnboardingRepository onboardingRepository,
  })  : _onboardingRepository = onboardingRepository,
        super(const OnboardingState(isLoading: true)) {
    _init();
  }

  final OnboardingRepository _onboardingRepository;

  /// Initializes the cubit by checking the current onboarding status.
  ///
  /// This method is called automatically when the cubit is created
  /// to determine if the user has already seen the onboarding flow.
  Future<void> _init() async {
    await _handleCheckOnboardingStatus();
  }

  /// Convenience method for checking onboarding status.
  ///
  /// This provides a direct API for the UI layer to trigger
  /// onboarding status checks while maintaining the event-driven architecture.
  Future<void> checkOnboardingStatus() async {
    await _handleCheckOnboardingStatus();
  }

  /// Convenience method for resetting onboarding status.
  ///
  /// This is primarily used during development and testing
  /// to reset the onboarding status for debugging purposes.
  Future<void> resetOnboarding() async {
    await _handleResetOnboarding();
  }

  /// Handles checking the onboarding status.
  ///
  /// This method coordinates with the repository to determine
  /// whether the user has already seen the onboarding flow.
  /// It manages loading and error states appropriately.
  Future<void> _handleCheckOnboardingStatus() async {
    safeEmit(state.copyWith(isLoading: true, hasError: false, clearException: true));

    final result = await _onboardingRepository.hasSeenOnboarding();

    if (result.isSuccess) {
      safeEmit(state.copyWith(
        hasSeenOnboarding: result.data,
        isLoading: false,
        hasError: false,
        clearException: true,
      ));
    } else {
      safeEmit(state.copyWith(
        isLoading: false,
        hasError: true,
        exception: result.exception,
      ));
    }
  }

  /// Handles marking onboarding as complete.
  ///
  /// This method saves the onboarding completion status and emits
  /// a business event to signal successful completion for navigation purposes.
  Future<void> handleAnyOnboardingButtonTap() async {
    safeEmit(state.copyWith(isLoading: true, hasError: false, clearException: true));

    final result = await _onboardingRepository.saveHasSeenOnboarding();

    if (result.isSuccess) {
      safeEmit(state.copyWith(
        hasSeenOnboarding: true,
        isLoading: false,
        hasError: false,
        clearException: true,
      ));

      // Emit business event for navigation
      safeEmitPresentation(const OnboardingCompleted());
    } else {
      safeEmit(state.copyWith(
        isLoading: false,
        hasError: true,
        exception: result.exception,
      ));
    }
  }

  /// Handles resetting the onboarding status.
  ///
  /// This method is primarily used during development and testing
  /// to reset the onboarding status for debugging purposes.
  Future<void> _handleResetOnboarding() async {
    safeEmit(state.copyWith(isLoading: true, hasError: false, clearException: true));

    final result = await _onboardingRepository.resetOnboarding();

    if (result.isSuccess) {
      safeEmit(state.copyWith(
        hasSeenOnboarding: false,
        isLoading: false,
        hasError: false,
        clearException: true,
      ));
    } else {
      safeEmit(state.copyWith(
        isLoading: false,
        hasError: true,
        exception: result.exception,
      ));
    }
  }

  /// Convenience method for clearing error state.
  ///
  /// Resets error conditions to allow the user to retry operations.
  void clearError() {
    safeEmit(state.copyWith(
      hasError: false,
      clearException: true,
    ));
  }
}