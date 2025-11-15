part of 'setup_story_setting_cubit.dart';

/// State definition for SetupStorySetting screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class SetupStorySettingState extends Equatable {
  const SetupStorySettingState({
    this.isLoading = false,
    this.hasError = false,
    this.availableSettings = const [],
    this.selectedSetting,
    this.exception,
  });

  final bool isLoading;
  final bool hasError;
  final List<StorySetting> availableSettings;
  final StorySetting? selectedSetting;
  final AppException? exception;

  SetupStorySettingState copyWith({
    bool? isLoading,
    bool? hasError,
    List<StorySetting>? availableSettings,
    StorySetting? Function()? selectedSetting,
    AppException? exception,
    bool clearException = false,
  }) {
    return SetupStorySettingState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      availableSettings: availableSettings ?? this.availableSettings,
      selectedSetting: selectedSetting != null ? selectedSetting() : this.selectedSetting,
      exception: clearException ? null : (exception ?? this.exception),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    hasError,
    availableSettings,
    selectedSetting,
    exception,
  ];
}