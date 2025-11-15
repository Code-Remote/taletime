import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/country/domain/entities/country.dart';
import 'package:taletime/features/country/domain/exceptions/country_exceptions.dart';

/// Repository interface for country operations.
/// 
/// This abstract class defines the contract for country-related operations
/// following clean architecture principles. It provides a clear API for
/// managing country selection and retrieval.
abstract class CountryRepository {
  /// Gets the currently selected country.
  /// 
  /// Returns the current [Country] or a default if none is selected.
  Future<Result<Country, CountryException>> getCurrentCountry();
  
  /// Sets the current country.
  /// 
  /// Updates the selected country for the application.
  /// This affects API calls and content localization.
  Future<Result<void, AppException>> setCurrentCountry(Country? country);
  
  /// Gets all available countries.
  ///
  /// Returns a list of all countries supported by the application.
  Future<Result<List<Country>, AppException>> getAvailableCountries();
  
  /// Presets the country based on device locale detection.
  ///
  /// Automatically detects the user's device locale and sets the appropriate
  /// country if a match is found. For Dutch locales (nl_NL), selects Netherlands.
  /// For Belgian locales (nl_BE, fr_BE, de_BE), selects Belgium.
  /// For other locales, leaves country unset for manual selection.
  Future<void> presetCountryFromLocale();
}