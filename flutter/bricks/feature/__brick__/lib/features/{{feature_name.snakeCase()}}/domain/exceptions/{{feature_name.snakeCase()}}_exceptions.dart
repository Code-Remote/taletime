import 'package:{{package_name.snakeCase()}}/core/exceptions/app_exception.dart';

/// Base exception for {{feature_name.pascalCase()}} feature
///
/// Uses sealed classes for exhaustive pattern matching.
/// Extends AppException (core base exception).
sealed class {{feature_name.pascalCase()}}Exception extends AppException {
  {{feature_name.pascalCase()}}Exception({required super.message});
}

/// Exception thrown when {{feature_name.sentenceCase()}} is not found
class {{feature_name.pascalCase()}}ExceptionNotFound extends {{feature_name.pascalCase()}}Exception {
  {{feature_name.pascalCase()}}ExceptionNotFound()
      : super(message: '{{feature_name.pascalCase()}} not found');
}
