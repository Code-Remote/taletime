import 'package:shared_preferences/shared_preferences.dart';
import 'package:taletime/core/di/di.dart';
import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/network/api_token_provider.dart';
import 'package:taletime/core/network/api_country_code_provider.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/core/services/firebase_service.dart';
import 'package:taletime/core/services/firebase_ai_service.dart';
import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/core/services/locale_detection_service.dart';
import 'package:taletime/core/services/text_size_service.dart';
import 'package:taletime/features/authentication/data/datasources/authentication_local_datasource.dart';
import 'package:taletime/features/country/data/datasources/country_local_datasource.dart';

import '../core/network/api_client_dio.dart';

/// Core app dependencies that must be initialized before feature dependencies.
///
/// The initialization order is critical to avoid circular dependencies:
/// 1. Storage services (no dependencies)
/// 2. Auth local datasource (depends on storage)
/// 3. Country local datasource (depends on storage)
/// 4. Provider interfaces (implemented by local datasources)
/// 5. API client (depends on providers)
///
/// This allows the auth feature to use the API client without circular deps,
/// since the API client only depends on the provider interfaces, not the
/// full authentication repository.
class AppPackageDependencies extends PackageDependencies {
  @override
  Future<void> runPostRegistrationActions(DIRegistrar di) async {
    // Register ThemeCubit after UserRepository is available
    di.registerFactory<ThemeCubit>(
      () => ThemeCubit(
        themeRepository: di(),
        userRepository: di(),
        textSizeService: di(),
      ),
    );
  }

  @override
  Future<void> register(DIRegistrar di) async {

    // Initialize Firebase and FCM first
    di.registerSingleton<FirebaseService>(FirebaseService());

    // Initialize Firebase AI service after Firebase
    di.registerSingletonAsync<FirebaseAIService>(
      () async {
        final aiService = FirebaseAIService();
        await aiService.initialize();
        return aiService;
      },
    );

    // 1. Core services with no dependencies
    di.registerSingleton<LocaleDetectionService>(LocaleDetectionService());

    di.registerLazySingleton<ThemeRepository>(ThemeRepositoryImpl.new);
    // ThemeCubit will be registered in post-registration after UserRepository is available

    di.registerSingleton<LocalStorageService>(LocalStorageService());

    // Text Size Service (depends on SharedPreferences)
    di.registerSingletonAsync<TextSizeService>(
      () async {
        final prefs = await SharedPreferences.getInstance();
        return TextSizeService(preferences: prefs);
      },
      disposingFunc: (service) async => service.dispose(),
    );

    // 2. Local data sources (depend on storage)
    // Authentication local data source (implements ApiTokenProvider)
    // Using async factory to ensure token is loaded before the datasource is ready
    di.registerSingletonAsync<AuthenticationLocalDataSource>(
      () => AuthenticationLocalDataSource.create(
        localStorageService: di.get<LocalStorageService>(),
      ),
    );

    // Wait for AuthenticationLocalDataSource to be fully initialized before proceeding
    await di.isReady<AuthenticationLocalDataSource>();

    // Country local data source (implements ApiCountryCodeProvider)
    di.registerSingleton<CountryLocalDataSource>(
      CountryLocalDataSource(localStorageService: di.get<LocalStorageService>()),
    );

    // 3. Register provider interfaces (implemented by local datasources)
    // These are the abstractions that ApiClient depends on
    di.registerSingleton<ApiTokenProvider>(di.get<AuthenticationLocalDataSource>());
    di.registerSingleton<ApiCountryCodeProvider>(di.get<CountryLocalDataSource>());

    // 4. Core network dependencies (depends on providers)
    // Now we can create the ApiClient with its dependencies
    di.registerFactory<ApiClient>(
      () => ApiClientDio(
        baseUrl: "https://api.example.com",
        tokenProvider: di.get<ApiTokenProvider>(),
        countryCodeProvider: di.get<ApiCountryCodeProvider>(),
      ),
    );
  }
}
