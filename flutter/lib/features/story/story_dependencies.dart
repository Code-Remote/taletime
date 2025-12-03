import 'package:taletime/core/di/di.dart';
import 'package:taletime/core/di/package_dependencies.dart';
import 'package:taletime/features/story/data/datasources/story_remote_datasource.dart';
import 'package:taletime/features/story/data/datasources/story_local_datasource.dart';
import 'package:taletime/features/story/data/repositories/story_repository_impl.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';
import 'package:taletime/features/story/domain/use_cases/generate_full_story.dart';
import 'package:taletime/features/story/domain/use_cases/get_story_settings.dart';
import 'package:taletime/features/story/presentation/story_cubit.dart';
import 'package:taletime/features/story/presentation/setup_story_setting/setup_story_setting_cubit.dart';
import 'package:taletime/features/story/presentation/setup_storyline/setup_storyline_cubit.dart';
import 'package:taletime/features/story/presentation/story_tale/story_tale_cubit.dart';
import 'package:taletime/features/story/presentation/story_end_share/story_end_share_cubit.dart';
import 'package:taletime/features/story/presentation/saved_story/saved_story_cubit.dart';
import 'package:taletime/features/story/services/story_creation_service.dart';
import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/core/services/firebase_ai_service.dart';

/// Dependency injection setup for Story feature
///
/// Registration patterns:
/// - registerLazySingleton: Created on first use, cached (data sources)
/// - registerSingleton: Eager initialization, shared instance (repositories)
/// - registerFactory: New instance for each screen (cubits)
class StoryDependencies extends PackageDependencies {
  @override
  Future<void> register(DIRegistrar di) async {
    // Register remote data source (API)
    di.registerLazySingleton<StoryRemoteDataSource>(
      () => StoryRemoteDataSourceApiImpl(apiClient: di()),
    );

    // Register local data source (persistent storage)
    di.registerLazySingleton<StoryLocalDataSource>(
      () => StoryLocalDataSource(localStorageService: di()),
    );

    // Register repository with all its dependencies
    // Note: FirebaseAIService is an async singleton, must be ready before use
    di.registerSingleton<StoryRepository>(
      StoryRepositoryImpl(
        remoteDataSource: di(),
        localDataSource: di(),
        aiService: di(),
        characterRepository: di(),
        userRepository: di(),
      ),
    );

    // Register story creation service as singleton (shared state across screens)
    di.registerLazySingleton<StoryCreationService>(
      () => StoryCreationService(),
    );

    // Register use cases as factories
    di.registerFactory<GenerateFullStory>(
      () => GenerateFullStory(di()),
    );

    di.registerFactory<GetStorySettings>(
      () => GetStorySettings(di()),
    );

    // Register cubit as factory (new instance per screen)
    di.registerFactory<StoryCubit>(
      () => StoryCubit(repository: di()),
    );

    // Register setup story setting cubit as factory
    di.registerFactory<SetupStorySettingCubit>(
      () => SetupStorySettingCubit(
        getStorySettings: di(),
        userRepository: di(),
      ),
    );

    // Register setup storyline cubit as factory
    di.registerFactory<SetupStorylineCubit>(
      () => SetupStorylineCubit(
        repository: di(),
        storyCreationService: di(),
      ),
    );

    // Register story tale cubit as factory
    di.registerFactory<StoryTaleCubit>(
      () => StoryTaleCubit(
        repository: di(),
      ),
    );

    // Register story end share cubit with parameter (Story)
    di.registerFactoryWithParam<StoryEndShareCubit, Story>(
      (story) => StoryEndShareCubit(
        repository: di(),
        story: story,
      ),
    );

    // Register saved story cubit as factory
    di.registerFactory<SavedStoryCubit>(
      () => SavedStoryCubit(
        repository: di(),
      ),
    );
  }
}
