part of 'setup_story_setting_cubit.dart';

/// Events for SetupStorySetting screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class SetupStorySettingEvent {
  const SetupStorySettingEvent();
}

/// Error event for showing exceptions to the user
class SetupStorySettingErrorEvent extends SetupStorySettingEvent {
  const SetupStorySettingErrorEvent(this.exception);

  final AppException exception;
}

/// Navigate to story line setup with selected setting
class NavigateToStoryLineSetup extends SetupStorySettingEvent {
  const NavigateToStoryLineSetup({required this.setting});

  final StorySetting setting;
}