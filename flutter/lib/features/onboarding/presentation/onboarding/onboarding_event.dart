part of 'onboarding_cubit.dart';

/// Sealed class representing all possible events in the onboarding feature.
///
/// Events are business-focused actions that can occur in the onboarding flow.
/// They follow clean architecture principles by focusing on business concepts
/// rather than UI-specific actions.
sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

/// Event indicating that the onboarding status should be checked.
///
/// This event is typically triggered when the app needs to determine
/// whether the user has already seen the onboarding flow.
class CheckOnboardingStatus extends OnboardingEvent {
  const CheckOnboardingStatus();
}

/// Event indicating that the user has completed the onboarding flow.
///
/// This event is triggered when the user finishes going through
/// the onboarding screens and should be marked as having seen onboarding.
class MarkOnboardingComplete extends OnboardingEvent {
  const MarkOnboardingComplete();
}

/// Event to reset the onboarding status for testing/debugging purposes.
///
/// This event is primarily used during development and testing
/// to allow resetting the onboarding status.
class ResetOnboarding extends OnboardingEvent {
  const ResetOnboarding();
}

/// Business event emitted when onboarding is successfully completed.
///
/// This is a presentation event that signals the UI layer to perform
/// navigation or other one-time actions after onboarding completion.
class OnboardingCompleted extends OnboardingEvent {
  const OnboardingCompleted();
}