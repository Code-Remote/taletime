import 'package:taletime/core/network/api_client.dart';

/// Remote data source interface for Story
///
/// Defines the contract for API operations.
abstract class StoryRemoteDataSource {
  // TODO: Add your remote data source methods here
}

/// API implementation of StoryRemoteDataSource
///
/// Wrapper around ApiClient for API communication.
class StoryRemoteDataSourceApiImpl implements StoryRemoteDataSource {
  StoryRemoteDataSourceApiImpl({
    required ApiClient apiClient,
  }) : _apiClient = apiClient;

  final ApiClient _apiClient;

  // TODO: Implement your remote data source methods here
}
