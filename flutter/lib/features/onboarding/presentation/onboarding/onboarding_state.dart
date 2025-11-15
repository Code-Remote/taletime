part of 'onboarding_cubit.dart';

class OnboardingState extends Equatable {
  const OnboardingState({
    this.hasSeenOnboarding = false,
    this.isLoading = false,
    this.hasError = false,
    this.exception,
  });

  /// Whether the user has already seen the onboarding flow
  final bool hasSeenOnboarding;

  /// Whether a loading operation is in progress
  final bool isLoading;

  /// Whether an error has occurred
  final bool hasError;

  /// Exception that occurred during onboarding operations
  final AppException? exception;

  /// Helper getters for common state checks
  bool get isInitial => !hasSeenOnboarding && !isLoading && !hasError;
  bool get needsOnboarding => !hasSeenOnboarding && !isLoading && !hasError;
  bool get hasData => !isLoading;

  /// Creates a copy of this state with updated values
  OnboardingState copyWith({
    bool? hasSeenOnboarding,
    bool? isLoading,
    bool? hasError,
    AppException? exception,
    bool clearException = false,
  }) {
    return OnboardingState(
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      exception: clearException ? null : (exception ?? this.exception),
    );
  }

  @override
  List<Object?> get props => [
        hasSeenOnboarding,
        isLoading,
        hasError,
        exception,
      ];
}