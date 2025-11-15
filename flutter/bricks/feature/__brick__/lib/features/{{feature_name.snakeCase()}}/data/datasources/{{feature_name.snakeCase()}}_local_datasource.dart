import 'package:{{package_name.snakeCase()}}/core/services/local_storage_service.dart';

/// Local data source for {{feature_name.pascalCase()}}
///
/// Handles local storage operations using LocalStorageService.
class {{feature_name.pascalCase()}}LocalDataSource {
  {{feature_name.pascalCase()}}LocalDataSource({
    required LocalStorageService localStorageService,
  }) : _localStorageService = localStorageService;

  final LocalStorageService _localStorageService;

  // TODO: Add your local storage methods here
}
