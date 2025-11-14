# TaleTime Technical Architecture Specification

## Architecture Overview

TaleTime follows Clean Architecture principles with a feature-based modular structure, using Flutter's BLoC pattern for state management and dependency injection for loose coupling.

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                     │
│  (Screens, Widgets, BLoCs/Cubits, States, Events)        │
├─────────────────────────────────────────────────────────┤
│                      Domain Layer                         │
│     (Entities, Use Cases, Repository Interfaces)         │
├─────────────────────────────────────────────────────────┤
│                        Data Layer                         │
│ (Models, Data Sources, Repository Implementations)        │
├─────────────────────────────────────────────────────────┤
│                     Infrastructure                        │
│      (Firebase AI, Local Storage, Network, Cache)        │
└─────────────────────────────────────────────────────────┘
```

## Feature Modules

### 1. User Feature
**Purpose**: Manage user age settings and preferences

**Structure**:
```
features/user/
├── domain/
│   ├── entities/
│   │   └── user_profile.dart
│   ├── repositories/
│   │   └── user_repository.dart
│   └── use_cases/
│       ├── get_user_age.dart
│       ├── set_user_age.dart
│       └── verify_adult_access.dart
├── data/
│   ├── models/
│   │   └── user_profile_model.dart
│   ├── datasources/
│   │   └── user_local_datasource.dart
│   └── repositories/
│       └── user_repository_impl.dart
└── presentation/
    ├── select_age/
    │   ├── select_age_screen.dart
    │   ├── select_age_cubit.dart
    │   └── select_age_state.dart
    └── settings/
        ├── settings_screen.dart
        ├── settings_cubit.dart
        └── settings_state.dart
```

### 2. Character Feature
**Purpose**: Character creation, customization, and persistence

**Structure**:
```
features/character/
├── domain/
│   ├── entities/
│   │   ├── character.dart
│   │   ├── character_type.dart
│   │   └── character_traits.dart
│   ├── repositories/
│   │   └── character_repository.dart
│   └── use_cases/
│       ├── generate_character.dart
│       ├── save_character.dart
│       └── get_character_templates.dart
├── data/
│   ├── models/
│   │   └── character_model.dart
│   ├── datasources/
│   │   ├── character_local_datasource.dart
│   │   └── character_remote_datasource.dart
│   └── repositories/
│       └── character_repository_impl.dart
└── presentation/
    ├── setup_character/
    │   ├── setup_character_screen.dart
    │   ├── setup_character_cubit.dart
    │   └── setup_character_state.dart
    ├── select_character/
    │   ├── select_character_screen.dart
    │   ├── select_character_cubit.dart
    │   └── select_character_state.dart
    └── widgets/
        ├── character_card.dart
        ├── trait_selector.dart
        └── character_preview.dart
```

### 3. Story Feature
**Purpose**: Story creation, generation, and interactive flow

**Structure**:
```
features/story/
├── domain/
│   ├── entities/
│   │   ├── story.dart
│   │   ├── story_page.dart
│   │   ├── story_setting.dart
│   │   ├── story_event.dart
│   │   └── story_template.dart
│   ├── repositories/
│   │   └── story_repository.dart
│   └── use_cases/
│       ├── generate_story_content.dart
│       ├── generate_story_image.dart
│       ├── save_story.dart
│       ├── load_story.dart
│       └── share_story.dart
├── data/
│   ├── models/
│   │   ├── story_model.dart
│   │   └── story_page_model.dart
│   ├── datasources/
│   │   ├── story_local_datasource.dart
│   │   └── story_remote_datasource.dart
│   └── repositories/
│       └── story_repository_impl.dart
└── presentation/
    ├── setup_setting/
    │   ├── setup_story_setting_screen.dart
    │   ├── setup_story_setting_cubit.dart
    │   └── setup_story_setting_state.dart
    ├── setup_storyline/
    │   ├── setup_storyline_screen.dart
    │   ├── setup_storyline_cubit.dart
    │   └── setup_storyline_state.dart
    ├── story_tale/
    │   ├── story_tale_screen.dart
    │   ├── story_tale_cubit.dart
    │   └── story_tale_state.dart
    ├── story_event/
    │   ├── story_tale_event_screen.dart
    │   ├── story_tale_event_cubit.dart
    │   └── story_tale_event_state.dart
    ├── story_end/
    │   ├── story_end_share_screen.dart
    │   ├── story_end_share_cubit.dart
    │   └── story_end_share_state.dart
    ├── story_library/
    │   ├── saved_story_screen.dart
    │   ├── saved_story_cubit.dart
    │   └── saved_story_state.dart
    └── widgets/
        ├── story_page_view.dart
        ├── choice_button.dart
        ├── story_template_editor.dart
        └── page_flip_animation.dart
```

### 4. Menu Feature
**Purpose**: Main navigation hub

**Structure**:
```
features/menu/
└── presentation/
    ├── main_menu_screen.dart
    ├── main_menu_cubit.dart
    ├── main_menu_state.dart
    └── widgets/
        └── menu_button.dart
```

## Core Module

```
core/
├── constants/
│   ├── app_constants.dart
│   ├── age_constants.dart
│   └── story_constants.dart
├── errors/
│   ├── app_exception.dart
│   └── failure.dart
├── usecases/
│   └── usecase.dart
├── utils/
│   ├── image_utils.dart
│   ├── story_utils.dart
│   └── age_filter.dart
├── widgets/
│   ├── loading_indicator.dart
│   ├── error_widget.dart
│   └── age_appropriate_text.dart
└── services/
    ├── firebase_ai_service.dart
    ├── storage_service.dart
    └── share_service.dart
```

## Data Models

### Character Model
```dart
class Character {
  final String id;
  final String name;
  final CharacterType type;
  final List<String> traits;
  final String imageUrl;
  final String imagePrompt;
  final Map<String, dynamic> metadata;
}
```

### Story Model
```dart
class Story {
  final String id;
  final String title;
  final Character character;
  final StorySetting setting;
  final List<StoryPage> pages;
  final DateTime createdAt;
  final AgeGroup ageGroup;
  final bool isComplete;
}
```

### StoryPage Model
```dart
class StoryPage {
  final int pageNumber;
  final String text;
  final String imageUrl;
  final StoryEvent? event;
  final Map<String, dynamic> metadata;
}
```

### StoryEvent Model
```dart
class StoryEvent {
  final String id;
  final String description;
  final List<Choice> choices;
  final int selectedChoice;
}
```

## State Management

### BLoC/Cubit Pattern
Each screen has its own Cubit managing state:

```dart
class StoryTaleCubit extends Cubit<StoryTaleState> {
  final GenerateStoryContent _generateStoryContent;
  final GenerateStoryImage _generateStoryImage;

  Future<void> handleNextPage() async {
    safeEmit(state.copyWith(isLoading: true));

    final contentResult = await _generateStoryContent(
      // parameters
    );

    if (contentResult.isSuccess) {
      // Handle success
    } else {
      // Handle error
    }
  }
}
```

### State Classes
```dart
class StoryTaleState extends Equatable {
  final Story? currentStory;
  final int currentPage;
  final bool isLoading;
  final AppException? error;

  @override
  List<Object?> get props => [
    currentStory,
    currentPage,
    isLoading,
    error,
  ];
}
```

## Firebase AI Integration

### Service Implementation
```dart
class FirebaseAIService {
  static const String NANOBANA_MODEL = 'nanobana';

  Future<String> generateImage({
    required String prompt,
    required AgeGroup ageGroup,
    String? referenceImage,
  }) async {
    // Implementation with NanoBanana for consistency
  }

  Future<String> generateStoryContent({
    required StoryContext context,
    required AgeGroup ageGroup,
  }) async {
    // Implementation with age-appropriate filters
  }
}
```

### Image Generation Strategy
1. Generate character reference image first
2. Store character description and image URL
3. Include character reference in all subsequent prompts
4. Use NanoBanana model for style consistency

## Local Storage

### SharedPreferences Keys
```dart
class StorageKeys {
  static const String userAge = 'user_age';
  static const String firstLaunch = 'first_launch';
  static const String savedStories = 'saved_stories';
  static const String currentStory = 'current_story';
}
```

### Image Storage
- Save generated images as base64 strings
- Compress images before storage
- Implement cleanup for old stories
- Cache frequently accessed images

## Navigation

### GoRouter Configuration
```dart
final router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => SplashScreen(),
    ),
    GoRoute(
      path: '/age-select',
      builder: (context, state) => SelectAgeScreen(),
    ),
    GoRoute(
      path: '/main-menu',
      builder: (context, state) => MainMenuScreen(),
    ),
    GoRoute(
      path: '/character/setup',
      builder: (context, state) => SetupCharacterScreen(),
    ),
    GoRoute(
      path: '/character/select',
      builder: (context, state) => SelectCharacterScreen(),
    ),
    // ... more routes
  ],
);
```

## Dependency Injection

### GetIt Configuration
```dart
final getIt = GetIt.instance;

void setupDependencies() {
  // Services
  getIt.registerLazySingleton<FirebaseAIService>(
    () => FirebaseAIService(),
  );

  // Data Sources
  getIt.registerLazySingleton<CharacterLocalDataSource>(
    () => CharacterLocalDataSourceImpl(),
  );

  // Repositories
  getIt.registerLazySingleton<CharacterRepository>(
    () => CharacterRepositoryImpl(
      localDataSource: getIt(),
      remoteDataSource: getIt(),
    ),
  );

  // Use Cases
  getIt.registerFactory(
    () => GenerateCharacter(getIt()),
  );

  // Cubits
  getIt.registerFactory(
    () => SetupCharacterCubit(
      generateCharacter: getIt(),
      saveCharacter: getIt(),
    ),
  );
}
```

## Error Handling

### AppException Types
```dart
abstract class AppException {
  final String message;
  final String? code;
}

class NetworkException extends AppException {}
class StorageException extends AppException {}
class GenerationException extends AppException {}
class ValidationException extends AppException {}
```

### Error Handling Pattern
```dart
Future<Result<T>> safeApiCall<T>(Future<T> Function() call) async {
  try {
    final result = await call();
    return Result.success(result);
  } on FirebaseException catch (e) {
    return Result.failure(GenerationException(e.message));
  } catch (e) {
    return Result.failure(UnknownException());
  }
}
```

## Performance Considerations

### Image Loading
- Implement progressive loading
- Use cached network images
- Compress images before storage
- Lazy load story library items

### State Optimization
- Use Equatable for state comparison
- Implement debouncing for user input
- Cache frequently accessed data
- Dispose resources properly

## Security Considerations

### Content Safety
- Pre-approved keyword lists per age group
- Content filtering in AI prompts
- Sanitize user input
- No external links in generated content

### Data Protection
- Local storage only (no cloud sync in MVP)
- No personal data collection
- Age verification for settings access
- Secure storage for sensitive settings

## Testing Strategy

### Unit Tests
- Test all use cases
- Test repository implementations
- Test cubits and state transitions
- Test utility functions

### Widget Tests
- Test screen layouts
- Test user interactions
- Test navigation flows
- Test error states

### Integration Tests
- Test complete story creation flow
- Test character generation and persistence
- Test story saving and loading
- Test age-appropriate content filtering

## Build Configuration

### Environment Variables
```dart
class Environment {
  static const String firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String nanoBananaModel = String.fromEnvironment('NANOBANA_MODEL_ID');
}
```

### Flavors
- Development: Mock AI responses, fast iteration
- Staging: Real AI, limited calls
- Production: Full features, optimized