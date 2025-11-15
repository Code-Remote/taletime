part of 'settings_cubit.dart';

/// Events for Settings feature
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class SettingsEvent {
  const SettingsEvent();
}

/// Event emitted after clearing local data
class SettingsEventLocalDataCleared extends SettingsEvent {
  const SettingsEventLocalDataCleared({
    required this.success,
    this.error,
  });

  final bool success;
  final String? error;
}

/// Event emitted when country reload fails
class SettingsEventCountryLoadError extends SettingsEvent {
  const SettingsEventCountryLoadError({
    required this.exception,
  });

  final AppException exception;
}

/// Event emitted when user reload fails
class SettingsEventUserLoadError extends SettingsEvent {
  const SettingsEventUserLoadError({
    required this.exception,
  });

  final AppException exception;
}

/// Event emitted when user logs out and should navigate to onboarding
class SettingsEventNavigateToOnboarding extends SettingsEvent {
  const SettingsEventNavigateToOnboarding();
}

/// Event to request parental verification for age change
class SettingsEventRequestParentalVerification extends SettingsEvent {
  const SettingsEventRequestParentalVerification({
    required this.targetAgeGroup,
  });

  final AgeGroup targetAgeGroup;
}

/// Event emitted when age group has been successfully changed
class SettingsEventAgeGroupChanged extends SettingsEvent {
  const SettingsEventAgeGroupChanged({
    required this.newAgeGroup,
  });

  final AgeGroup newAgeGroup;
}

/// Event emitted when age change fails
class SettingsEventAgeChangeError extends SettingsEvent {
  const SettingsEventAgeChangeError({
    required this.exception,
  });

  final AppException exception;
}

/// Event emitted when text size has been successfully changed
class SettingsEventTextSizeChanged extends SettingsEvent {
  const SettingsEventTextSizeChanged({
    required this.newTextSize,
  });

  final TextSizeScale newTextSize;
}

/// Event emitted when text size change fails
class SettingsEventTextSizeChangeError extends SettingsEvent {
  const SettingsEventTextSizeChangeError({
    required this.exception,
  });

  final AppException exception;
}
