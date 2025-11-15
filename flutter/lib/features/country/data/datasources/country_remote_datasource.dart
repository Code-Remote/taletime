import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/serialization_exception.dart';
import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/network/api_endpoints.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/country/data/models/country_model.dart';

/// Remote data source for country operations.
///
/// This class handles all remote API calls for country-related functionality.
abstract class CountryRemoteDataSource {
  /// Fetches available countries from the API.
  ///
  /// Returns a Result containing either a list of countries or an AppException.
  Future<Result<List<CountryModel>, AppException>> getAvailableCountries();
}

/// Implementation of CountryRemoteDataSource using the API client.
class CountryRemoteDataSourceApiImpl implements CountryRemoteDataSource {
  CountryRemoteDataSourceApiImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  // Map the API response to CountryModel objects
  // Response format:
  // [{
  //   "channel_id": 3,
  //   "country_code": "NL",
  //   "country_name": "Nederland",
  //   "flag": "https://media.deal.nl/shipping_countries/1352211/nl-flag.png"
  // }]
  @override
  Future<Result<List<CountryModel>, AppException>> getAvailableCountries() async {
    // Using the available shipping countries endpoint
    final result = await _apiClient.get<List<dynamic>>(ApiEndpoints.availableShippingCountries);
    if (result.isSuccess) {
      try {
        return result.map((countriesData) {
          return countriesData.map((countryData) {
            final data = countryData as Map<String, dynamic>;
            final code = data['country_code'] as String;
            final name = data['country_name'] as String;
            final flagUrl = data['flag'] as String;
            final channelId = data['channel_id'] as int;

            return CountryModel(code: code, name: name, channelId: channelId, flagUrl: flagUrl);
          }).toList();
        });
      } catch (e) {
        return Result.failure(ParseException('Failed to parse country data: $e'));
      }
    } else {
      return Result.failure(result.exception);
    }
  }
}
