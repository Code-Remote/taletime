import 'package:taletime/core/di/di.dart';
import 'package:taletime/core/di/package_dependencies.dart';
import 'package:taletime/features/character/data/datasources/character_remote_datasource.dart';
import 'package:taletime/features/character/data/datasources/character_local_datasource.dart';
import 'package:taletime/features/character/data/repositories/character_repository_impl.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/character/domain/use_cases/generate_character_names.dart';
import 'package:taletime/features/character/domain/use_cases/generate_character_image.dart';
import 'package:taletime/features/character/domain/use_cases/get_color_suggestions.dart';
import 'package:taletime/features/character/domain/use_cases/get_trait_suggestions.dart';
import 'package:taletime/features/character/domain/use_cases/save_character.dart';
import 'package:taletime/features/character/presentation/character_cubit.dart';
import 'package:taletime/features/character/presentation/setup_character/setup_character_cubit.dart';
import 'package:taletime/features/character/presentation/select_character/select_character_cubit.dart';
import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/services/local_storage_service.dart';

/// Dependency injection setup for Character feature
///
/// Registration patterns:
/// - registerLazySingleton: Created on first use, cached (data sources)
/// - registerSingleton: Eager initialization, shared instance (repositories)
/// - registerFactory: New instance for each screen (cubits)
class CharacterDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register remote data source (API)
    di.registerLazySingleton<CharacterRemoteDataSource>(
      () => CharacterRemoteDataSourceApiImpl(apiClient: di()),
    );

    // Register local data source (persistent storage)
    di.registerLazySingleton<CharacterLocalDataSource>(
      () => CharacterLocalDataSource(localStorageService: di()),
    );

    // Register repository with all its dependencies
    di.registerSingleton<CharacterRepository>(
      CharacterRepositoryImpl(
        remoteDataSource: di(),
        localDataSource: di(),
        userRepository: di(),
        firebaseAIService: di(),
      ),
    );

    // Register use cases
    di.registerFactory<GenerateCharacterNames>(
      () => GenerateCharacterNames(di()),
    );

    di.registerFactory<GenerateCharacterImage>(
      () => GenerateCharacterImage(di()),
    );

    di.registerFactory<GetColorSuggestions>(
      () => GetColorSuggestions(di()),
    );

    di.registerFactory<GetTraitSuggestions>(
      () => GetTraitSuggestions(di()),
    );

    di.registerFactory<SaveCharacter>(
      () => SaveCharacter(di()),
    );

    // Register cubit as factory (new instance per screen)
    di.registerFactory<CharacterCubit>(
      () => CharacterCubit(repository: di()),
    );

    // Register SetupCharacterCubit
    di.registerFactory<SetupCharacterCubit>(
      () => SetupCharacterCubit(
        getTraitSuggestions: di(),
        getColorSuggestions: di(),
        generateCharacterNames: di(),
        generateCharacterImage: di(),
      ),
    );

    // Register SelectCharacterCubit
    di.registerFactory<SelectCharacterCubit>(
      () => SelectCharacterCubit(
        repository: di(),
        generateCharacterImage: di(),
        saveCharacter: di(),
      ),
    );
  }
}
