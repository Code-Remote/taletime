import 'package:taletime/core/network/api_client.dart';

/// Remote data source interface for Settings
///
/// Defines the contract for API operations.
abstract class SettingsRemoteDataSource {
  // TODO: Add your remote data source methods here
}

/// API implementation of SettingsRemoteDataSource
///
/// Wrapper around ApiClient for API communication.
class SettingsRemoteDataSourceApiImpl implements SettingsRemoteDataSource {
  SettingsRemoteDataSourceApiImpl({
    required ApiClient apiClient,
  }) : _apiClient = apiClient;

  final ApiClient _apiClient;

  // TODO: Implement your remote data source methods here
}
