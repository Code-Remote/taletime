import 'package:app_links/app_links.dart';
import 'package:taletime/core/di/di.dart';
import 'package:taletime/features/deeplink/data/datasources/deeplink_local_datasource.dart';
import 'package:taletime/features/deeplink/data/repositories/deeplink_repository_app_links_impl.dart';
import 'package:taletime/features/deeplink/domain/repositories/deeplink_repository.dart';
import 'package:taletime/features/deeplink/presentation/deeplink_cubit.dart';

/// Dependency injection setup for Deeplink feature
///
/// Registration patterns:
/// - registerLazySingleton: Created on first use, cached (data sources)
/// - registerSingleton: Eager initialization, shared instance (repositories, services)
/// - registerFactory: New instance for each screen (cubits)
class DeeplinkDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register local data source (persistent storage)
    di.registerLazySingleton<DeeplinkLocalDataSource>(() => DeeplinkLocalDataSource(localStorageService: di()));

    // Register repository with all its dependencies
    di.registerSingleton<DeeplinkRepository>(
      DeeplinkRepositoryAppLinksImpl(localDataSource: di(), applinks: AppLinks()),
    );

    // Register cubit as factory (new instance per screen)
    di.registerFactory<DeeplinkCubit>(() => DeeplinkCubit(
      authenticationRepository: di(),
      deeplinkRepository: di(),
      userRepository: di(),
    ));
  }
}
