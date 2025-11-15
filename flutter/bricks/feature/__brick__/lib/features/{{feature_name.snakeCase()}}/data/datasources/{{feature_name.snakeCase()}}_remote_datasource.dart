import 'package:{{package_name.snakeCase()}}/core/network/api_client.dart';

/// Remote data source interface for {{feature_name.pascalCase()}}
///
/// Defines the contract for API operations.
abstract class {{feature_name.pascalCase()}}RemoteDataSource {
  // TODO: Add your remote data source methods here
}

/// API implementation of {{feature_name.pascalCase()}}RemoteDataSource
///
/// Wrapper around ApiClient for API communication.
class {{feature_name.pascalCase()}}RemoteDataSourceApiImpl implements {{feature_name.pascalCase()}}RemoteDataSource {
  {{feature_name.pascalCase()}}RemoteDataSourceApiImpl({
    required ApiClient apiClient,
  }) : _apiClient = apiClient;

  final ApiClient _apiClient;

  // TODO: Implement your remote data source methods here
}
