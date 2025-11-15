import 'package:taletime/core/di/di_registrar.dart';
import 'package:taletime/core/di/package_dependencies.dart';
import 'package:taletime/features/authentication/data/datasources/authentication_remote_datasource.dart';
import 'package:taletime/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/authentication/presentation/authentication_wrapper/authentication_wrapper_cubit.dart';
import 'package:taletime/features/authentication/presentation/forgot_password/forgot_password_cubit.dart';
import 'package:taletime/features/authentication/presentation/login/login_cubit.dart';
import 'package:taletime/features/authentication/presentation/registration/registration_cubit.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_cubit.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_params.dart';

class AuthenticationDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Local datasource is already implemented in AppPackage for token Provider reasons
    // Register authentication remote data source
    di.registerLazySingleton<AuthenticationRemoteDataSource>(() => AuthenticationRemoteDataSourceImpl(apiClient: di()));

    // Register authentication repository
    di.registerSingleton<AuthenticationRepository>(
      AuthenticationRepositoryProdImpl(remoteDataSource: di(), localDataSource: di()),
    );

    // Register AuthenticationWrapperCubit as a singleton for global auth state management
    di.registerLazySingleton<AuthenticationWrapperCubit>(
      () => AuthenticationWrapperCubit(authenticationRepository: di()),
    );

    // Register login cubit as factory for per-screen instances
    di.registerFactory<LoginCubit>(() => LoginCubit(authenticationRepository: di()));
    di.registerFactory<ForgotPasswordCubit>(() => ForgotPasswordCubit(authenticationRepository: di()));
    di.registerFactory<RegistrationCubit>(() => RegistrationCubit(authenticationRepository: di()));
    di.registerFactoryWithParam<SetPasswordCubit, SetPasswordParams>(
      (params) => SetPasswordCubit(authenticationRepository: di(), params: params),
    );
  }
}
