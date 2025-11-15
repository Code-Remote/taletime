part of 'select_country_cubit.dart';


/// Represents the current state of the country selection feature.
///
/// This state manages the available countries, current selection, and
/// loading/error states for the country selection process.
class SelectCountryState extends Equatable {
  const SelectCountryState({
    this.availableCountries = const [],
    this.selectedCountry,
    this.isLoading = false,
    this.exception,
  });

  /// List of countries available for selection
  final List<Country> availableCountries;

  /// The country that is currently selected by the user (for preview)
  final Country? selectedCountry;

  /// Whether a loading operation is in progress
  final bool isLoading;

  /// Whether an error has occurred
  bool get hasError => exception != null;

  /// Error message to display to the user
  final AppException? exception;

  /// Helper getters for common state checks
  bool get hasCountries => availableCountries.isNotEmpty;
  bool get isInitial => !hasCountries && !isLoading && !hasError;
  bool get hasData => hasCountries && !isLoading;

  /// Creates a copy of this state with updated values
  SelectCountryState copyWith({
    List<Country>? availableCountries,
    Country? selectedCountry,
    bool? isLoading,
    AppException? exception,
    bool clearSelectedCountry = false,
    bool clearErrorMessage = false,
  }) {
    return SelectCountryState(
      availableCountries: availableCountries ?? this.availableCountries,
      selectedCountry: clearSelectedCountry ? null : (selectedCountry ?? this.selectedCountry),
      isLoading: isLoading ?? this.isLoading,
      exception: clearErrorMessage ? null : (exception ?? this.exception),
    );
  }

  @override
  List<Object?> get props => [
        availableCountries,
        selectedCountry,
        isLoading,
        exception,
      ];
}