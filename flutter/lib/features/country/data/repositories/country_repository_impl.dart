import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/services/locale_detection_service.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/country/domain/entities/country.dart';
import 'package:taletime/features/country/domain/exceptions/country_exceptions.dart';
import 'package:taletime/features/country/domain/repositories/country_repository.dart';
import 'package:taletime/features/country/data/datasources/country_local_datasource.dart';
import 'package:taletime/features/country/data/datasources/country_remote_datasource.dart';

/// Implementation of CountryRepository coordinating data sources.
///
/// This repository manages country selection by coordinating between
/// local storage and remote API, implementing caching strategies and
/// fallback mechanisms.
class CountryRepositoryImpl implements CountryRepository {
  CountryRepositoryImpl({
    required CountryLocalDataSource localDataSource,
    required CountryRemoteDataSource remoteDataSource,
    required LocaleDetectionService localeDetectionService,
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource,
       _localeDetectionService = localeDetectionService;

  final CountryLocalDataSource _localDataSource;
  final CountryRemoteDataSource _remoteDataSource;
  final LocaleDetectionService _localeDetectionService;

  @override
  Future<Result<Country, CountryException>> getCurrentCountry() async {
    final result = await _localDataSource.getCurrentCountry();
    if (result.isSuccess) {
      return Result.success(result.data.toEntity());
    } else {
      return Result.failure(CountryNotSetException());
    }
  }

  @override
  Future<Result<List<Country>, AppException>> getAvailableCountries() async {
    final result = await _remoteDataSource.getAvailableCountries();
    if (result.isSuccess) {
      //TODO cache the countries locally if needed
      return Success(result.data.map((countryModel) => countryModel.toEntity()).toList());
    } else {
      return Result.failure(result.exception);
    }
  }

  @override
  Future<Result<void, AppException>> setCurrentCountry(Country? country) async =>
      _localDataSource.setCurrentCountry(country);

  @override
  Future<void> presetCountryFromLocale() async {
    final result = await _localDataSource.getCurrentCountry();
    if (result.isFailure) {
      final detectedCountryCode = _localeDetectionService.detectCountryFromDeviceLocale();
      if (detectedCountryCode != null) {
        final country = _createCountryFromDeviceCode(detectedCountryCode);
        await setCurrentCountry(country);
      }
    }
  }
}

Country _createCountryFromDeviceCode(String countryCode) {
  switch (countryCode) {
    case 'BE':
      return const Country(
        code: 'BE',
        name: 'België',
        flagUrl: 'https://media.deal.nl/shipping_countries/1352415/be-flag.png"',
        channelId: 5,
      );
    default:
      return const Country(
        code: 'NL',
        name: 'Nederland',
        flagUrl: 'https://media.deal.nl/shipping_countries/1352211/nl-flag.png',
        channelId: 3,
      );
  }
}
