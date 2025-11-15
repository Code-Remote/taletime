import 'package:{{package_name.snakeCase()}}/core/di/di.dart';
import 'package:{{package_name.snakeCase()}}/core/di/package_dependencies.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/data/datasources/{{feature_name.snakeCase()}}_remote_datasource.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/data/datasources/{{feature_name.snakeCase()}}_local_datasource.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/data/repositories/{{feature_name.snakeCase()}}_repository_impl.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/domain/repositories/{{feature_name.snakeCase()}}_repository.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/{{feature_name.snakeCase()}}_cubit.dart';
import 'package:{{package_name.snakeCase()}}/core/network/api_client.dart';
import 'package:{{package_name.snakeCase()}}/core/services/local_storage_service.dart';

/// Dependency injection setup for {{feature_name.pascalCase()}} feature
///
/// Registration patterns:
/// - registerLazySingleton: Created on first use, cached (data sources)
/// - registerSingleton: Eager initialization, shared instance (repositories)
/// - registerFactory: New instance for each screen (cubits)
class {{feature_name.pascalCase()}}Dependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register remote data source (API)
    di.registerLazySingleton<{{feature_name.pascalCase()}}RemoteDataSource>(
      () => {{feature_name.pascalCase()}}RemoteDataSourceApiImpl(apiClient: di()),
    );

    // Register local data source (persistent storage)
    di.registerLazySingleton<{{feature_name.pascalCase()}}LocalDataSource>(
      () => {{feature_name.pascalCase()}}LocalDataSource(localStorageService: di()),
    );

    // Register repository with all its dependencies
    di.registerSingleton<{{feature_name.pascalCase()}}Repository>(
      {{feature_name.pascalCase()}}RepositoryImpl(
        remoteDataSource: di(),
        localDataSource: di(),
      ),
    );

    // Register cubit as factory (new instance per screen)
    di.registerFactory<{{feature_name.pascalCase()}}Cubit>(
      () => {{feature_name.pascalCase()}}Cubit(repository: di()),
    );
  }
}
