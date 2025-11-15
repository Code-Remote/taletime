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
  });

  final bool isLoading;
  final bool isGuest;
  final bool isUnknown;
  final String? userName;
  final String? selectedCountryLabel;
  final String? appVersion;
  final AgeGroup? ageGroup;

  SettingsState copyWith({
    bool? isLoading,
    bool? isGuest,
    bool? isUnknown,
    String? userName,
    String? selectedCountryLabel,
    String? appVersion,
    AgeGroup? ageGroup,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      isGuest: isGuest ?? this.isGuest,
      isUnknown: isUnknown ?? this.isUnknown,
      userName: userName ?? this.userName,
      selectedCountryLabel: selectedCountryLabel ?? this.selectedCountryLabel,
      appVersion: appVersion ?? this.appVersion,
      ageGroup: ageGroup ?? this.ageGroup,
    );
  }

  @override
  List<Object?> get props => [isLoading, isGuest, isUnknown, userName, selectedCountryLabel, appVersion, ageGroup];
}
