part of 'settings_cubit.dart';

/// State definition for Settings screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class SettingsState extends Equatable {
  const SettingsState({
    this.isLoading = false,
    this.isGuest = true,
    this.isUnknown = false,
    this.userName,
    this.selectedCountryLabel,
    this.appVersion,
    this.ageGroup,
    this.textSize,
  });

  final bool isLoading;
  final bool isGuest;
  final bool isUnknown;
  final String? userName;
  final String? selectedCountryLabel;
  final String? appVersion;
  final AgeGroup? ageGroup;
  final TextSizeScale? textSize;

  SettingsState copyWith({
    bool? isLoading,
    bool? isGuest,
    bool? isUnknown,
    String? userName,
    String? selectedCountryLabel,
    String? appVersion,
    AgeGroup? ageGroup,
    TextSizeScale? textSize,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      isGuest: isGuest ?? this.isGuest,
      isUnknown: isUnknown ?? this.isUnknown,
      userName: userName ?? this.userName,
      selectedCountryLabel: selectedCountryLabel ?? this.selectedCountryLabel,
      appVersion: appVersion ?? this.appVersion,
      ageGroup: ageGroup ?? this.ageGroup,
      textSize: textSize ?? this.textSize,
    );
  }

  @override
  List<Object?> get props => [isLoading, isGuest, isUnknown, userName, selectedCountryLabel, appVersion, ageGroup, textSize];
}
