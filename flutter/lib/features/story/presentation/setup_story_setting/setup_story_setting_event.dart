part of 'setup_story_setting_cubit.dart';

/// Events for SetupStorySetting screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class SetupStorySettingEvent {
  const SetupStorySettingEvent();
}

/// Error event for showing exceptions to the user
class SetupStorySettingEventError extends SetupStorySettingEvent {
  const SetupStorySettingEventError(this.exception);

  final AppException exception;
}

/// Navigate to story line setup with selected setting
class SetupStorySettingEventNavigateToStoryLineSetup extends SetupStorySettingEvent {
  const SetupStorySettingEventNavigateToStoryLineSetup({required this.setting});

  final StorySetting setting;
}