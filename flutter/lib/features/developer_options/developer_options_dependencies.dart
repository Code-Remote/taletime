import 'package:taletime/core/di/di.dart';
import 'package:taletime/features/developer_options/presentation/developer_options_cubit.dart';

/// Dependency injection setup for DeveloperOptions feature
///
/// Registration patterns:
/// - registerFactory: New instance for each screen (cubits)
class DeveloperOptionsDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register cubit as factory (new instance per screen)
    di.registerFactory<DeveloperOptionsCubit>(
      () => DeveloperOptionsCubit(firebaseService: di()),
    );
  }
}
