import 'package:taletime/core/network/api_client.dart';

/// Remote data source interface for Character
///
/// Defines the contract for API operations.
abstract class CharacterRemoteDataSource {
  // TODO: Add your remote data source methods here
}

/// API implementation of CharacterRemoteDataSource
///
/// Wrapper around ApiClient for API communication.
class CharacterRemoteDataSourceApiImpl implements CharacterRemoteDataSource {
  CharacterRemoteDataSourceApiImpl({
    required ApiClient apiClient,
  }) : _apiClient = apiClient;

  final ApiClient _apiClient;

  // TODO: Implement your remote data source methods here
}
