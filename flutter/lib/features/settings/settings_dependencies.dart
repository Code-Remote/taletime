import 'package:taletime/core/di/di.dart';
import 'package:taletime/core/di/package_dependencies.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/settings/data/datasources/settings_remote_datasource.dart';
import 'package:taletime/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:taletime/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:taletime/features/settings/domain/repositories/settings_repository.dart';
import 'package:taletime/features/settings/presentation/settings_cubit.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/services/local_storage_service.dart';

/// Dependency injection setup for Settings feature
///
/// Registration patterns:
/// - registerLazySingleton: Created on first use, cached (data sources)
/// - registerSingleton: Eager initialization, shared instance (repositories)
/// - registerFactory: New instance for each screen (cubits)
class SettingsDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register remote data source (API)
    di.registerLazySingleton<SettingsRemoteDataSource>(
      () => SettingsRemoteDataSourceApiImpl(apiClient: di()),
    );

    // Register local data source (persistent storage)
    di.registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(localStorageService: di()),
    );

    // Register repository with all its dependencies
    di.registerSingleton<SettingsRepository>(
      SettingsRepositoryImpl(
        remoteDataSource: di(),
        localDataSource: di(),
      ),
    );

    // Register cubit as factory (new instance per screen)
    di.registerFactory<SettingsCubit>(
      () {
        // Get the current user state synchronously to avoid UI jump
        final userRepository = di.get<UserRepository>();
        final currentUserState = userRepository.currentUserState;

        return SettingsCubit(
          localStorageService: di(),
          authenticationRepository: di(),
          countryRepository: di(),
          userRepository: userRepository,
          textSizeService: di(),
          initialUserState: currentUserState,
        );
      },
    );
  }
}
