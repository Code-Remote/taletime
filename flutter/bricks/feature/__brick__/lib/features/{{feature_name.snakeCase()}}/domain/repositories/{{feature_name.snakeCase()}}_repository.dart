import 'package:{{package_name.snakeCase()}}/core/utils/result.dart';
import 'package:{{package_name.snakeCase()}}/core/exceptions/app_exception.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/domain/entities/{{feature_name.snakeCase()}}.dart';

/// Repository interface for {{feature_name.pascalCase()}}
///
/// Defines the contract between presentation and data layers.
abstract class {{feature_name.pascalCase()}}Repository {
  /// Fetches a {{feature_name.pascalCase()}} entity
  ///
  /// Returns a [Result] containing either:
  /// - Success: A [{{feature_name.pascalCase()}}] entity
  /// - Failure: An [AppException] (e.g., {{feature_name.pascalCase()}}ExceptionNotFound)
  Future<Result<{{feature_name.pascalCase()}}Entity, AppException>> get{{feature_name.pascalCase()}}();

  // TODO: Add your additional repository methods here
}
