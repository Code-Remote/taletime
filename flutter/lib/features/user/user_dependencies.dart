import 'package:taletime/core/di/di_registrar.dart';
import 'package:taletime/core/di/package_dependencies.dart';
import 'package:taletime/features/authentication/data/datasources/authentication_local_datasource.dart';
import 'package:taletime/features/user/data/datasources/user_remote_datasource.dart';
import 'package:taletime/features/user/data/datasources/user_local_datasource.dart';
import 'package:taletime/features/user/data/repositories/user_repository_impl.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/features/user/presentation/user_account/user_account_cubit.dart';
import 'package:taletime/features/user/presentation/select_age/select_age_cubit.dart';

/// Dependency injection configuration for the User feature
class UserDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register user remote data source
    di.registerLazySingleton<UserRemoteDataSource>(() => UserRemoteDataSourceImpl(apiClient: di()));

    // Register user local data source
    di.registerLazySingleton<UserLocalDataSource>(UserLocalDataSourceImpl.new);

    // Register user repository
    di.registerLazySingleton<UserRepository>(
      () {
        return UserRepositoryImpl(
          remoteDataSource: di(),
          localDataSource: di(),
          tokenProvider: di(),
        );
      },
    );

    // Register UserAccount screen cubit with initial user from repository
    di.registerFactory<UserAccountCubit>(() {
      final repository = di<UserRepository>();
      final currentUserState = repository.currentUserState;
      final initialUser = currentUserState.isAuthenticated ? currentUserState.user : null;

      return UserAccountCubit(
        repository: repository,
        initialUser: initialUser,
      );
    });

    // Register SelectAge screen cubit
    di.registerFactory<SelectAgeCubit>(
      () => SelectAgeCubit(repository: di()),
    );
  }
}
