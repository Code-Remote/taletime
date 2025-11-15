import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/country/domain/entities/country.dart';
import 'package:taletime/features/country/domain/exceptions/country_exceptions.dart';
import 'package:taletime/features/country/domain/repositories/country_repository.dart';

part 'select_country_event.dart';

part 'select_country_state.dart';

/// Cubit responsible for managing country selection state and business logic.
///
/// This cubit handles loading available countries, country selection,
/// and saving the selected country. It follows clean architecture principles
/// by coordinating with the domain layer through the repository pattern
/// and managing presentation state effectively.
class SelectCountryCubit extends Cubit<SelectCountryState>
    with BlocPresentationMixin<SelectCountryState, SelectCountryEvent> {
  /// Creates a country selection cubit with required dependencies.
  ///
  /// All dependencies are injected to enable testing and maintain loose coupling.
  SelectCountryCubit({required CountryRepository countryRepository})
    : _countryRepository = countryRepository,
      super(const SelectCountryState(isLoading: true)) {
    _loadCountries();
  }

  final CountryRepository _countryRepository;

  /// Convenience method for selecting a country.
  void selectCountry(Country country) {
    safeEmit(state.copyWith(selectedCountry: country, clearErrorMessage: true));
  }

  Future<void> handleNextTap() async {
    safeEmit(state.copyWith(isLoading: true, clearErrorMessage: true));

    final result = await _countryRepository.setCurrentCountry(state.selectedCountry);

    if (result.isSuccess) {
      safeEmitPresentation(CountrySavedSuccessfully());
    } else {
      safeEmit(state.copyWith(isLoading: false, exception: result.exception));
    }
  }

  Future<void> _loadCountries() async {
    // Load available countries and current country in parallel
    final results = await Future.wait([
      _countryRepository.getAvailableCountries(),
      _countryRepository.getCurrentCountry(),
    ]);

    final availableCountriesResult = results[0] as Result<List<Country>, AppException>;
    final currentCountryResult = results[1] as Result<Country?, CountryException>;

    if (availableCountriesResult.isSuccess) {
      final availableCountries = availableCountriesResult.data;
      final currentCountry = currentCountryResult.isSuccess ? currentCountryResult.data : null;

      safeEmit(
        state.copyWith(
          availableCountries: availableCountries,
          selectedCountry: currentCountry,
          isLoading: false,
          clearErrorMessage: true,
        ),
      );
    } else {
      safeEmit(state.copyWith(isLoading: false, exception: availableCountriesResult.exception));
    }
  }

  void reloadCountries() {
    safeEmit(state.copyWith(isLoading: true, clearErrorMessage: true));
    _loadCountries();
  }
}
