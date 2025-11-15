part of '{{screen_name.snakeCase()}}_cubit.dart';

/// State definition for {{screen_name.pascalCase()}} screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class {{screen_name.pascalCase()}}State extends Equatable {
  const {{screen_name.pascalCase()}}State({
    this.isLoading = false,
    this.{{feature_name.camelCase()}},
  });

  final bool isLoading;
  final {{feature_name.pascalCase()}}? {{feature_name.camelCase()}};

  // TODO: Add your additional state properties here
  // Example:
  // final List<{{feature_name.pascalCase()}}> items;
  // final AppException? exception;

  {{screen_name.pascalCase()}}State copyWith({
    bool? isLoading,
    {{feature_name.pascalCase()}}? {{feature_name.camelCase()}},
  }) {
    return {{screen_name.pascalCase()}}State(
      isLoading: isLoading ?? this.isLoading,
      {{feature_name.camelCase()}}: {{feature_name.camelCase()}} ?? this.{{feature_name.camelCase()}},
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    {{feature_name.camelCase()}},
    // TODO: Add your additional state properties to props
  ];
}