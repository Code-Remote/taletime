import 'package:taletime/core/di/di.dart';
import 'package:taletime/core/di/package_dependencies.dart';
import 'package:taletime/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:taletime/features/notifications/data/datasources/notifications_local_datasource.dart';
import 'package:taletime/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:taletime/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:taletime/features/notifications/presentation/notifications_cubit.dart';
import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/services/local_storage_service.dart';

/// Dependency injection setup for Notifications feature
///
/// Registration patterns:
/// - registerLazySingleton: Created on first use, cached (data sources)
/// - registerSingleton: Eager initialization, shared instance (repositories)
/// - registerFactory: New instance for each screen (cubits)
class NotificationsDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register remote data source (API)
    di.registerLazySingleton<NotificationsRemoteDataSource>(
      () => NotificationsRemoteDataSourceApiImpl(apiClient: di()),
    );

    // Register local data source (persistent storage)
    di.registerLazySingleton<NotificationsLocalDataSource>(
      () => NotificationsLocalDataSource(localStorageService: di()),
    );

    // Register repository with all its dependencies
    di.registerSingleton<NotificationsRepository>(
      NotificationsRepositoryImpl(
        remoteDataSource: di(),
        localDataSource: di(),
        firebaseService: di(),
        tokenProvider: di(),
      ),
    );

    // Register cubit as factory (new instance per screen)
    di.registerFactory<NotificationsCubit>(() => NotificationsCubit(repository: di()));
  }
}
