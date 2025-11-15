part of 'select_age_cubit.dart';

/// State definition for SelectAge screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class SelectAgeState extends Equatable {
  const SelectAgeState({
    this.isLoading = false,
    this.isSaving = false,
    this.selectedAgeGroup,
    this.user,
  });

  /// Whether initial data is being loaded
  final bool isLoading;

  /// Whether age selection is being saved
  final bool isSaving;

  /// Currently selected age group
  final AgeGroup? selectedAgeGroup;

  /// Current user entity
  final UserEntity? user;

  SelectAgeState copyWith({
    bool? isLoading,
    bool? isSaving,
    AgeGroup? selectedAgeGroup,
    UserEntity? user,
    bool clearAgeGroup = false,
  }) {
    return SelectAgeState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      selectedAgeGroup: clearAgeGroup ? null : (selectedAgeGroup ?? this.selectedAgeGroup),
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSaving,
        selectedAgeGroup,
        user,
      ];
}