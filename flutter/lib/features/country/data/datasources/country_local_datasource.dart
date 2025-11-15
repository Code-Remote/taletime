import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/serialization_exception.dart';
import 'package:taletime/core/network/api_country_code_provider.dart';
import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/country/data/models/country_model.dart';
import 'package:taletime/features/country/domain/entities/country.dart';
import 'package:taletime/features/country/domain/exceptions/country_exceptions.dart';

/// Local data source for country operations using LocalStorageService.
///
/// This class handles all local storage operations for country selection
/// and implements the ApiCountryCodeProvider interface to provide
/// country codes to the API client.
class CountryLocalDataSource implements ApiCountryCodeProvider {
  CountryLocalDataSource({required LocalStorageService localStorageService})
    : _localStorage = localStorageService;

  final LocalStorageService _localStorage;

  // Storage keys
  static const String _selectedCountryKey = 'selected_country';
  static const String _countriesListKey = 'countries_list';

  CountryModel? _selectedCountryModelCache;
  List<CountryModel>? _availableCountriesCache;

  Future<Result<CountryModel, CountryException>> getCurrentCountry() async {
    if (_selectedCountryModelCache != null) {
      return Result.success(_selectedCountryModelCache!);
    }

    final countryResult = await _localStorage.read(_selectedCountryKey);
    if (countryResult.isSuccess) {
      final countryModel = CountryModel.fromJson(jsonDecode(countryResult.data));
      _selectedCountryModelCache = countryModel;
      return Result.success(countryModel);
    } else {
      return Result.failure(CountryNotSetException());
    }
  }

  @override
  Future<String> getCountryCode() async {
    final code = _selectedCountryModelCache?.code;
    if (code != null) {
      return code;
    }
    final result = await getCurrentCountry();
    if (result.isSuccess) {
      return result.data.code;
    } else {
      return 'NL';
    }
  }

  /// Store a list of countries in both memory and localStorage
  Future<Result<void, AppException>> storeCountriesList(List<CountryModel> countries) async {
    final jsonString = jsonEncode(countries.map((c) => c.toJson()).toList());
    final result = await _localStorage.write(_countriesListKey, jsonString);
    
    if (result.isSuccess) {
      _availableCountriesCache = countries;
      return const Result.success(null);
    } else {
      return Result.failure(result.exception);
    }
  }

  /// Get the list of countries from memory cache or localStorage
  Future<Result<List<CountryModel>, AppException>> getCountriesList() async {
    // Return from memory cache if available
    if (_availableCountriesCache != null) {
      return Result.success(_availableCountriesCache!);
    }
    // Try to load from localStorage
    final countriesResult = await _localStorage.read(_countriesListKey);
    if (countriesResult.isSuccess) {
      try {
        final List<dynamic> jsonList = jsonDecode(countriesResult.data);
        final countries = jsonList.map((json) => CountryModel.fromJson(json)).toList();
        _availableCountriesCache = countries;
        // unawaited(storeCountriesList(countries));
        return Result.success(countries);
      } catch (e) {
        return Result.failure(ParseException('Failed to parse countries list: $e'));
      }
    } else {
      return Result.failure(countriesResult.exception);
    }
  }

  /// Find a country by country code from the cached list
  Future<Result<CountryModel, AppException>> _findCountryByCode(String code) async {
    final countriesResult = await getCountriesList();
    if (countriesResult.isSuccess) {
      final country = countriesResult.data.where((c) => c.code == code).firstOrNull;
      if (country != null) {
        return Result.success(country);
      } else {
        return Result.failure(CountryNotSetException());
      }
    } else {
      return Result.failure(countriesResult.exception);
    }
  }

  Future<Result<void, AppException>> setCurrentCountry(Country? country) async {
    if (country == null) {
      // Fallback to NL from cached countries
      final nlCountryResult = await _findCountryByCode('NL');
      if (nlCountryResult.isSuccess) {
        final jsonString = jsonEncode(nlCountryResult.data.toJson());
        final result = await _localStorage.write(_selectedCountryKey, jsonString);
        if (result.isSuccess) {
          _selectedCountryModelCache = nlCountryResult.data;
          return const Result.success(null);
        } else {
          return Result.failure(result.exception);
        }
      } else {
        return Result.failure(nlCountryResult.exception);
      }
    }

    final countryModel = country is CountryModel ? country : CountryModel.fromEntity(country);
    final jsonString = jsonEncode(countryModel.toJson());
    final result = await _localStorage.write(_selectedCountryKey, jsonString);
    if (result.isSuccess) {
      _selectedCountryModelCache = countryModel;
      return const Result.success(null);
    } else {
      return Result.failure(result.exception);
    }
  }

  @override
  Future<void> setCountryCode(String countryCode) {
    throw UnimplementedError();
  }
}
