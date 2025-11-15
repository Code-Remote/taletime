import 'package:taletime/core/di/di_registrar.dart';
import 'package:taletime/core/di/package_dependencies.dart';
import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:taletime/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:taletime/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:taletime/features/onboarding/presentation/onboarding/onboarding_cubit.dart';

/// Configures dependency injection for the onboarding feature.
///
/// This class registers all dependencies needed for the onboarding feature
/// including repositories, data sources, and future presentation layer components.
class OnboardingDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register local data source
    di.registerLazySingleton<OnboardingLocalDataSource>(
      () => OnboardingLocalDataSource(storageService: di.get<LocalStorageService>()),
    );
    // Register repository
    di.registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(localDataSource: di.get<OnboardingLocalDataSource>()),
    );

    // Register cubits
    di.registerFactory<OnboardingCubit>(
      () => OnboardingCubit(onboardingRepository: di.get<OnboardingRepository>()),
    );

  }
}
