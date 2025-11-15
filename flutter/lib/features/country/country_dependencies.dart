import 'package:taletime/core/di/di_registrar.dart';
import 'package:taletime/core/di/package_dependencies.dart';
import 'package:taletime/features/country/data/datasources/country_remote_datasource.dart';
import 'package:taletime/features/country/data/repositories/country_repository_impl.dart';
import 'package:taletime/features/country/domain/repositories/country_repository.dart';
import 'package:taletime/features/country/presentation/select_country_cubit.dart';

/// Configures dependency injection for the country feature.
///
/// This class registers all dependencies needed for the country feature
/// including repositories, data sources, and future presentation layer components.
class CountryDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Note: The CountryLocalDataSource is registered in AppPackageDependencies
    // as it implements ApiCountryCodeProvider which is needed by the ApiClient.
    // This method registers the remaining feature-specific dependencies.

    // Register remote data source
    di.registerLazySingleton<CountryRemoteDataSource>(() => CountryRemoteDataSourceApiImpl(apiClient: di()));

    // Register repository with locale detection service
    di.registerSingleton<CountryRepository>(CountryRepositoryImpl(
      localDataSource: di(),
      remoteDataSource: di(),
      localeDetectionService: di(),
    ));

    // Register cubit
    di.registerFactory<SelectCountryCubit>(() => SelectCountryCubit(countryRepository: di()));
  }
}
