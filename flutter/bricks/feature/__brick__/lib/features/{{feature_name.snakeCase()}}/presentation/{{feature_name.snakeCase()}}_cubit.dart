import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:{{package_name.snakeCase()}}/core/extensions/bloc_base_extensions.dart';
import 'package:{{package_name.snakeCase()}}/core/exceptions/app_exception.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/domain/entities/{{feature_name.snakeCase()}}.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/domain/repositories/{{feature_name.snakeCase()}}_repository.dart';

part '{{feature_name.snakeCase()}}_state.dart';
part '{{feature_name.snakeCase()}}_event.dart';

/// Cubit for {{feature_name.pascalCase()}} screen
///
/// Extends Cubit<{{feature_name.pascalCase()}}State> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class {{feature_name.pascalCase()}}Cubit extends Cubit<{{feature_name.pascalCase()}}State>
    with BlocPresentationMixin<{{feature_name.pascalCase()}}State, {{feature_name.pascalCase()}}Event> {
  {{feature_name.pascalCase()}}Cubit({
    required {{feature_name.pascalCase()}}Repository repository,
  })  : _repository = repository,
        super(const {{feature_name.pascalCase()}}State());

  final {{feature_name.pascalCase()}}Repository _repository;

  /// Demo method showing the pattern for loading data
  Future<void> handle{{feature_name.pascalCase()}}Tap() async {
    safeEmit(state.copyWith(isLoading: true));

    // TODO: Replace with your actual repository method
    final result = await _repository.get{{feature_name.pascalCase()}}();

    if (result.isSuccess) {
      final {{feature_name.camelCase()}} = result.data!;
      safeEmit(state.copyWith(
        isLoading: false,
        {{feature_name.camelCase()}}: {{feature_name.camelCase()}},
      ));
    } else {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation({{feature_name.pascalCase()}}ErrorEvent(result.exception));
    }
  }

  // TODO: Add your additional cubit methods here
}
