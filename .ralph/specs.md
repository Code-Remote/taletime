# TaleTime - Complete Project Specifications

## Table of Contents
1. [Executive Summary](#executive-summary)
2. [Features Specification](#features-specification)
3. [Technical Architecture](#technical-architecture)
4. [UI/UX Flow](#uiux-flow)
5. [Firebase AI Integration](#firebase-ai-integration)

---

# Executive Summary

## Overview

TaleTime is an MVP mobile application designed for children ages 3-12 that enables them to create unique, interactive stories. Unlike traditional books with predefined narratives, TaleTime empowers children to become the protagonist of their own adventures by:
- Creating or selecting personalized characters
- Choosing story settings and themes
- Making decisions that influence the story direction
- Generating age-appropriate content and visuals

## Core Value Proposition

**For**: Parents of children aged 3-12 who want engaging, educational, and creative content for their kids

**Who need**: Interactive storytelling experiences that adapt to their child's age, interests, and choices

**TaleTime is**: A mobile story creation app

**That**: Enables children to create personalized, interactive stories with AI-generated content and images

**Unlike**: Traditional books or static story apps

**Our product**: Adapts to each child's choices, maintains character consistency throughout the story, and provides age-appropriate content that grows with the child

## Target Audience

### Primary Users
- **Children aged 3-12**, segmented into three age groups:
  - Early Childhood (3-5 years)
  - Elementary (6-8 years)
  - Pre-teen (9-12 years)

### Secondary Users
- **Parents/Guardians** who:
  - Want educational and entertaining content for their children
  - Value screen time that promotes creativity and literacy
  - Seek age-appropriate digital experiences

## Key Features

### 1. Age-Appropriate Content
- Age selection screen on first launch
- Content filtering based on age group
- Progressively complex narratives for older children
- Visual style adaptation for different age ranges

### 2. Character Creation System
- Pre-made character templates for quick start
- Customizable character generation using descriptive keywords
- Character types: Animals, Mythical Creatures, People, Robots
- Persistent character appearance throughout the story

### 3. Story World Building
- Multiple setting categories:
  - Natural environments
  - Historical settings
  - Futuristic settings
  - Fantasy settings
  - Urban settings
- Visual generation of story environments
- Setting influences story themes and events

### 4. Interactive Story Creation
- Mad-libs style story setup with clickable keywords
- Dynamic story generation based on choices
- Decision points that branch the narrative
- Age-appropriate vocabulary and themes

### 5. Visual Storytelling
- AI-generated illustrations using Firebase AI with NanoBanana
- Consistent character representation across all images
- Page-turning animations for immersive reading
- Visual style matching selected age group

### 6. Story Management
- Save completed stories locally
- Share stories with family and friends
- Story library for reviewing past adventures
- Delete unwanted stories

## Technical Requirements

### Platform
- Flutter for cross-platform development (iOS and Android)
- Clean architecture with feature-based organization
- BLoC pattern for state management

### Core Technologies
- **Firebase AI**: Story text generation and image generation
- **NanoBanana Model**: Character consistency in image generation
- **Local Storage**: Story persistence using shared preferences
- **Secure Storage**: Age settings and parental controls

### Key Technical Constraints
- Character image consistency across all story pages (critical requirement)
- Offline story viewing capability
- Age-appropriate content filtering
- Responsive design for various screen sizes

## Success Criteria

### MVP Success Metrics
1. **Functional Completeness**
   - All 10 screens implemented and functional
   - Age-appropriate content generation working
   - Character consistency maintained in 90%+ of generated images
   - Story saving and sharing functional

2. **User Experience**
   - Children can complete story creation without adult help (age 6+)
   - Average story creation time under 10 minutes
   - Clear visual cues and navigation

3. **Technical Quality**
   - App loads in under 3 seconds
   - No crashes during story creation
   - Images generate within 5-10 seconds
   - Stories persist correctly

## Scope Boundaries

### In Scope (MVP)
- Character creation with AI generation
- Story setting selection
- Interactive story creation with decision points
- Local story storage
- Basic sharing functionality
- Age-appropriate content filtering

### Out of Scope (Future Versions)
- Multi-language support
- Voice narration
- Collaborative story creation
- Cloud storage/sync
- In-app purchases
- Advanced parental controls
- Story templates library
- Educational curriculum alignment

## Risk Mitigation

### Technical Risks
- **Character Consistency**: Using NanoBanana model specifically for consistency
- **Content Appropriateness**: Pre-defined keyword lists per age group
- **Performance**: Implement loading states and progressive generation

### User Experience Risks
- **Complexity for Young Users**: Visual-first interface with minimal text
- **Parent Concerns**: Age gate and content filtering systems

## Development Priorities

1. **Phase 1**: Core infrastructure and age selection
2. **Phase 2**: Character creation and generation
3. **Phase 3**: Story setup and setting selection
4. **Phase 4**: Interactive story flow and events
5. **Phase 5**: Save, share, and story management
6. **Phase 6**: Polish and testing

## Version 1.0 Definition of Done

- [ ] All 10 screens implemented and tested
- [ ] Character generation with consistency working
- [ ] Story generation with age-appropriate content
- [ ] Decision-based branching narratives functional
- [ ] Save and share features operational
- [ ] No critical bugs or crashes
- [ ] Passes user acceptance testing with target age groups

---

# Features Specification

## Feature Categories

### 1. User Management Features

#### F1.1: Age Selection and Verification
**Priority**: Critical
**Description**: Age-appropriate content filtering system

**Functional Requirements**:
- Display age selection screen on first app launch
- Provide three age ranges: 3-5, 6-8, 9-12 years
- Store age selection in secure local storage
- Apply age filter to all content generation
- Allow age change through settings (with adult verification)

**Age Group Characteristics**:
- **3-5 years**: Simple vocabulary, basic plots, bright colors, familiar animals
- **6-8 years**: Moderate complexity, adventure themes, diverse characters
- **9-12 years**: Complex narratives, moral choices, sophisticated themes

**Adult Verification** (Nice to have):
- Simple puzzle or math question for settings access
- Prevents young children from changing age settings

### 2. Character Management Features

#### F2.1: Character Creation System
**Priority**: Critical
**Description**: Interactive character builder with AI generation

**Functional Requirements**:
- Display character creation interface with visual options
- Provide pre-made character templates (at least 5 per category)
- Generate custom characters based on keyword selection
- Support character naming with generated suggestions

**Character Categories**:
| Category | Examples | Keywords |
|----------|----------|----------|
| Animals | Lions, Bears, Dogs, Cats | brave, friendly, clever, playful |
| Mythical | Dragons, Unicorns, Fairies | magical, powerful, wise, mysterious |
| People | Pirates, Knights, Princesses, Superheroes | strong, smart, kind, adventurous |
| Robots | Robots, Androids, Transformers | helpful, fast, shiny, futuristic |

#### F2.2: Character Customization
**Priority**: High
**Description**: Personalization options for characters

**Customization Options**:
- Name selection (manual input or generated suggestions)
- Appearance traits (3-5 selectable keywords per category)
- Personality traits (3-5 selectable keywords)
- Color preferences (for generation hints)

**Technical Requirements**:
- Store character data in structured format
- Include character details in all image generation prompts
- Maintain character reference for story consistency

#### F2.3: Character Persistence
**Priority**: Critical
**Description**: Maintain character consistency across story

**Requirements**:
- Save generated character image as base reference
- Include character description in every image prompt
- Use NanoBanana model for style consistency
- Display same character in all story scenes

### 3. Story Creation Features

#### F3.1: Story Setting Selection
**Priority**: High
**Description**: World-building interface for story environment

**Setting Categories**:
| Type | Examples | Age Suitability |
|------|----------|-----------------|
| Natural | Forests, Mountains, Beaches, Deserts | All ages |
| Historical | Castles, Medieval towns, Ancient civilizations | 6+ |
| Futuristic | Space stations, Alien worlds, Future cities | 6+ |
| Fantasy | Enchanted forests, Magic kingdoms, Mythical lands | All ages |
| Urban | City streets, Parks, Schools, Playgrounds | All ages |

**Functional Requirements**:
- Visual selection interface with preview images
- Age-appropriate filtering of settings
- Setting influences available story elements
- Generate background images based on setting

#### F3.2: Story Template System
**Priority**: Critical
**Description**: Mad-libs style story setup

**Template Structure**:
```
A [CHARACTER] who discovers a [OBJECT] that gives them the power to [ABILITY]
```

**Replaceable Elements**:
- CHARACTER: Auto-filled from character creation
- OBJECT: Clickable to show age-appropriate options
- ABILITY: Clickable to show thematic options

**Requirements**:
- Highlight clickable elements with color/border
- Provide 5-10 options per replaceable element
- Options filtered by age group
- Generate complete story premise from selections

#### F3.3: Dynamic Story Generation
**Priority**: Critical
**Description**: AI-powered story content creation

**Requirements**:
- Generate 3-5 sentences per story page
- Maintain narrative coherence
- Include character name and traits in narrative
- Age-appropriate vocabulary and themes
- Generate 5-8 pages per story

### 4. Interactive Story Features

#### F4.1: Decision Points
**Priority**: High
**Description**: Branching narrative choices

**Functional Requirements**:
- Present 2 choice options at decision points
- Choices affect story direction
- Visual representation of choices (buttons/cards)
- Age-appropriate decision complexity

**Decision Types by Age**:
- **3-5**: Simple choices (left/right, yes/no)
- **6-8**: Action choices (help/explore, fight/flee)
- **9-12**: Moral choices (truth/lie, share/keep)

#### F4.2: Story Flow Management
**Priority**: High
**Description**: Navigation through story pages

**Requirements**:
- Page-by-page progression
- Page flip animation between scenes
- Progress indicator (page X of Y)
- Back navigation to review previous pages
- Consistent "Next" button placement

#### F4.3: Visual Story Elements
**Priority**: Critical
**Description**: AI-generated illustrations

**Requirements**:
- One illustration per story page
- Character appears in every illustration
- Setting-appropriate backgrounds
- Age-appropriate art style
- Loading states during generation

### 5. Story Management Features

#### F5.1: Story Saving
**Priority**: Critical
**Description**: Local storage of completed stories

**Data to Save**:
- Story title (auto-generated or custom)
- Character information
- All story text pages
- All generated images
- Creation date
- Reading progress

**Requirements**:
- Automatic save on story completion
- Manual save option during creation
- Unique story identifiers
- Efficient image storage

#### F5.2: Story Library
**Priority**: High
**Description**: Browse and manage saved stories

**Features**:
- Grid/list view of saved stories
- Story preview (cover image + title)
- Sort by date created
- Search by story title
- Delete individual stories
- Bulk delete option

#### F5.3: Story Sharing
**Priority**: Medium
**Description**: Export and share stories

**Sharing Options**:
- Generate shareable story file
- Share via system share sheet
- Include all images and text
- Watermark with app branding

### 6. User Interface Features

#### F6.1: Navigation System
**Priority**: Critical
**Description**: App-wide navigation structure

**Main Navigation**:
- Main Menu (hub screen)
- Create Story flow
- Story Library
- Settings

**Requirements**:
- Clear back navigation
- Progress indicators in creation flow
- Consistent navigation patterns
- Child-friendly iconography

#### F6.2: Visual Design System
**Priority**: High
**Description**: Age-appropriate UI design

**Design Requirements by Age**:
- **3-5**: Large buttons, bright colors, minimal text, picture-heavy
- **6-8**: Balanced text/images, playful fonts, animated feedback
- **9-12**: More text options, subtle animations, mature color palette

#### F6.3: Loading and Feedback
**Priority**: High
**Description**: User feedback during operations

**Requirements**:
- Loading animations during AI generation
- Progress bars for multi-step processes
- Success/error messages (visual + text)
- Estimated wait times for generation

### 7. Settings and Configuration

#### F7.1: App Settings
**Priority**: Medium
**Description**: User preferences and configuration

**Settings Options**:
- Change age group (with verification)
- Sound effects toggle
- Animation speed
- Text size adjustment
- Clear all stories
- About/help section

#### F7.2: Parental Controls
**Priority**: Medium (MVP Nice-to-have)
**Description**: Parent-only access features

**Features**:
- Password/PIN protection for settings
- Usage statistics
- Content filtering preferences
- Story approval mode (future)

## Feature Dependencies

```mermaid
graph TD
    F1.1[Age Selection] --> F2.1[Character Creation]
    F1.1 --> F3.1[Story Settings]
    F2.1 --> F3.2[Story Template]
    F3.1 --> F3.2
    F3.2 --> F3.3[Story Generation]
    F3.3 --> F4.1[Decision Points]
    F4.1 --> F4.2[Story Flow]
    F4.2 --> F5.1[Story Saving]
    F5.1 --> F5.2[Story Library]
    F5.2 --> F5.3[Story Sharing]
```

## MVP Feature Set

### Phase 1 (Core Foundation)
- F1.1: Age Selection
- F6.1: Navigation System
- F7.1: Basic Settings

### Phase 2 (Character System)
- F2.1: Character Creation
- F2.2: Character Customization
- F2.3: Character Persistence

### Phase 3 (Story Creation)
- F3.1: Story Settings
- F3.2: Story Template
- F3.3: Story Generation

### Phase 4 (Interactive Elements)
- F4.1: Decision Points
- F4.2: Story Flow
- F4.3: Visual Elements

### Phase 5 (Management)
- F5.1: Story Saving
- F5.2: Story Library
- F5.3: Story Sharing

### Phase 6 (Polish)
- F6.2: Visual Design
- F6.3: Loading/Feedback
- F7.2: Parental Controls (if time permits)

## Acceptance Criteria

Each feature must meet these criteria:
1. Functions correctly for all three age groups
2. Handles errors gracefully
3. Provides appropriate user feedback
4. Maintains data consistency
5. Performs within acceptable time limits
6. Follows platform UI guidelines

---

# Technical Architecture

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

---

# UI/UX Flow

## User Journey Overview

```mermaid
graph LR
    A[App Launch] --> B{First Time?}
    B -->|Yes| C[Select Age Screen]
    B -->|No| D[Main Menu]
    C --> D
    D --> E[Create Story]
    D --> F[Saved Stories]
    D --> G[Settings]
    E --> H[Character Setup]
    H --> I[Character Select]
    I --> J[Story Setting]
    J --> K[Story Line Setup]
    K --> L[Story Tale]
    L --> M{Event?}
    M -->|Yes| N[Story Event]
    M -->|No| O{Last Page?}
    N --> L
    O -->|No| L
    O -->|Yes| P[Story End/Share]
    P --> D
```

## Screen Specifications

### 1. Select Age Screen
**Route**: `/age-select`
**First Display**: Only on first app launch

#### Layout
```
┌─────────────────────────┐
│      TaleTime           │
│                         │
│   How old are you?      │
│                         │
│   ┌─────────────┐       │
│   │   3-5       │       │
│   │   years     │       │
│   └─────────────┘       │
│                         │
│   ┌─────────────┐       │
│   │   6-8       │       │
│   │   years     │       │
│   └─────────────┘       │
│                         │
│   ┌─────────────┐       │
│   │   9-12      │       │
│   │   years     │       │
│   └─────────────┘       │
│                         │
└─────────────────────────┘
```

#### Components
- Large, colorful age range buttons
- Fun animations on hover/tap
- Child-friendly illustrations for each age group
- No back button (mandatory selection)

#### Interactions
- Tap age range → Save to SharedPreferences → Navigate to Main Menu

### 2. Main Menu Screen
**Route**: `/main-menu`

#### Layout
```
┌─────────────────────────┐
│      TaleTime           │
│                         │
│   ┌─────────────┐       │
│   │  📖         │       │
│   │ Create New  │       │
│   │   Story     │       │
│   └─────────────┘       │
│                         │
│   ┌─────────────┐       │
│   │  📚         │       │
│   │   Saved     │       │
│   │  Stories    │       │
│   └─────────────┘       │
│                         │
│   ┌─────────────┐       │
│   │  ⚙️         │       │
│   │  Settings   │       │
│   └─────────────┘       │
│                         │
└─────────────────────────┘
```

#### Components
- Large, touch-friendly buttons
- Animated icons
- Background matching age group theme
- Optional: Character mascot

#### Interactions
- Create New Story → Navigate to Character Setup
- Saved Stories → Navigate to Story Library
- Settings → Navigate to Settings

### 3. Setup Character Screen
**Route**: `/character/setup`

#### Layout
```
┌─────────────────────────┐
│  ← Create Your Hero     │
├─────────────────────────┤
│                         │
│  Hero Name:             │
│  ┌──────────────────┐   │
│  │ [Generated name] │   │
│  └──────────────────┘   │
│                         │
│  What kind of hero?     │
│  [Animal] [Mythical]    │
│  [Person] [Robot]       │
│                         │
│  Hero Traits:           │
│  [Brave] [Friendly]     │
│  [Smart] [Funny]        │
│  [Strong] [Kind]        │
│                         │
│  Colors:                │
│  [Red] [Blue] [Green]   │
│  [Yellow] [Purple]      │
│                         │
│     [Generate Hero →]   │
│                         │
└─────────────────────────┘
```

#### Components
- Text field with generated name placeholder
- Filter chips for hero type selection
- Trait selection chips (max 3)
- Color preference chips
- Generate button

#### Interactions
- Type selection → Update available traits
- Trait selection → Visual feedback (max 3)
- Generate Hero → Show loading → Navigate to Select Character

### 4. Select Character Screen
**Route**: `/character/select`

#### Layout
```
┌─────────────────────────┐
│  ← Choose Your Hero     │
├─────────────────────────┤
│                         │
│  Generating heroes...   │
│                         │
│  ┌────────┬────────┐    │
│  │        │        │    │
│  │ Hero 1 │ Hero 2 │    │
│  │        │        │    │
│  └────────┴────────┘    │
│                         │
│  ┌────────┬────────┐    │
│  │        │        │    │
│  │ Hero 3 │ Hero 4 │    │
│  │        │        │    │
│  └────────┴────────┘    │
│                         │
│     [Regenerate]        │
│                         │
└─────────────────────────┘
```

#### Components
- Loading animation during generation
- Grid of 4 generated character images
- Selection border on tap
- Regenerate button
- Auto-proceed when character selected

#### Interactions
- Tap character → Highlight selection → Navigate to Story Setting
- Regenerate → Generate new batch of characters

### 5. Setup Story Setting Screen
**Route**: `/story/setting`

#### Layout
```
┌─────────────────────────┐
│  ← Choose Your World    │
├─────────────────────────┤
│                         │
│  Where will your        │
│  adventure happen?      │
│                         │
│  ┌─────────────────┐    │
│  │ 🏰 Castle      │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │ 🌳 Forest      │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │ 🚀 Space       │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │ 🏙️ City        │    │
│  └─────────────────┘    │
│                         │
└─────────────────────────┘
```

#### Components
- Visual setting cards with illustrations
- Age-appropriate options only
- Animated selection feedback

#### Interactions
- Tap setting → Save selection → Navigate to Story Line Setup

### 6. Setup Story Line Screen
**Route**: `/story/setup`

#### Layout
```
┌─────────────────────────┐
│  ← Create Your Story    │
├─────────────────────────┤
│                         │
│  Tap the colored words  │
│  to change them!        │
│                         │
│  A [young wizard]       │
│  who discovers a        │
│  [magic amulet]         │
│  that gives them        │
│  the power to           │
│  [control time]         │
│                         │
│                         │
│    [Start Adventure →]  │
│                         │
└─────────────────────────┘
```

#### Components
- Story template with highlighted keywords
- Bottom sheet selector for keyword options
- Visual preview of changes

#### Keyword Selection Bottom Sheet
```
┌─────────────────────────┐
│  Choose one:            │
│                         │
│  • magic amulet         │
│  • ancient sword        │
│  • golden compass       │
│  • crystal ball         │
│  • enchanted book       │
│                         │
└─────────────────────────┘
```

#### Interactions
- Tap keyword → Show bottom sheet with options
- Select option → Update template → Close sheet
- Start Adventure → Navigate to Story Tale

### 7. Story Tale Screen
**Route**: `/story/tale`

#### Layout
```
┌─────────────────────────┐
│  Page 1 of 8            │
├─────────────────────────┤
│                         │
│  ┌─────────────────┐    │
│  │                 │    │
│  │  Story Image    │    │
│  │                 │    │
│  └─────────────────┘    │
│                         │
│  Once upon a time,      │
│  [Hero Name] found      │
│  a magic amulet in      │
│  the enchanted forest.  │
│  It glowed with a       │
│  mysterious light...    │
│                         │
│        [Next →]         │
│                         │
└─────────────────────────┘
```

#### Components
- Story image (AI-generated)
- Story text (3-5 sentences)
- Page indicator
- Next button
- Page flip animation

#### Interactions
- Next → Page flip animation → Load next page or event

### 8. Story Tale Event Screen
**Route**: `/story/event`

#### Layout
```
┌─────────────────────────┐
│  What should [Hero]     │
│  do next?               │
├─────────────────────────┤
│                         │
│  ┌─────────────────┐    │
│  │                 │    │
│  │  Event Image    │    │
│  │                 │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │   Follow the    │    │
│  │   glowing path  │    │
│  │       🌟        │    │
│  └─────────────────┘    │
│                         │
│  ┌─────────────────┐    │
│  │  Investigate    │    │
│  │   the sounds    │    │
│  │       🔍        │    │
│  └─────────────────┘    │
│                         │
└─────────────────────────┘
```

#### Components
- Event description
- Two choice cards with icons
- Visual feedback on selection

#### Interactions
- Tap choice → Animate selection → Generate story branch → Navigate to Story Tale

### 9. Story End Share Screen
**Route**: `/story/end`

#### Layout
```
┌─────────────────────────┐
│    The End! 🎉          │
├─────────────────────────┤
│                         │
│  Great job, [Hero]!     │
│                         │
│  ┌─────────────────┐    │
│  │                 │    │
│  │  Final Image    │    │
│  │                 │    │
│  └─────────────────┘    │
│                         │
│  Your story has been    │
│  saved!                 │
│                         │
│  ┌──────────────────┐   │
│  │   Share Story    │   │
│  │       📤         │   │
│  └──────────────────┘   │
│                         │
│  ┌──────────────────┐   │
│  │   New Story      │   │
│  │       ✨         │   │
│  └──────────────────┘   │
│                         │
│  ┌──────────────────┐   │
│  │   Main Menu      │   │
│  │       🏠         │   │
│  └──────────────────┘   │
│                         │
└─────────────────────────┘
```

#### Components
- Celebration animation
- Final story image
- Share button
- Navigation options

#### Interactions
- Share → Open system share sheet
- New Story → Navigate to Character Setup
- Main Menu → Navigate to Main Menu

### 10. Saved Stories Screen
**Route**: `/stories`

#### Layout
```
┌─────────────────────────┐
│  ← My Stories           │
├─────────────────────────┤
│                         │
│  ┌────────┬────────┐    │
│  │ Story 1│ Story 2│    │
│  │        │        │    │
│  │ [Date] │ [Date] │    │
│  └────────┴────────┘    │
│                         │
│  ┌────────┬────────┐    │
│  │ Story 3│ Story 4│    │
│  │        │        │    │
│  │ [Date] │ [Date] │    │
│  └────────┴────────┘    │
│                         │
│  [Delete Mode]          │
│                         │
└─────────────────────────┘
```

#### Components
- Grid view of story covers
- Story title and date
- Delete mode toggle
- Long press for options

#### Interactions
- Tap story → Open story viewer
- Long press → Show options (Share, Delete)
- Delete mode → Select multiple → Confirm delete

### 11. Settings Screen
**Route**: `/settings`

#### Layout
```
┌─────────────────────────┐
│  ← Settings             │
├─────────────────────────┤
│                         │
│  Age Group              │
│  [6-8 years]    [🔒]    │
│                         │
│  ─────────────────      │
│                         │
│  Sound Effects          │
│  [ON] ○───────          │
│                         │
│  ─────────────────      │
│                         │
│  Text Size              │
│  A [━━━━●━━━] A         │
│                         │
│  ─────────────────      │
│                         │
│  Clear All Stories      │
│  [Delete All]           │
│                         │
│  ─────────────────      │
│                         │
│  About TaleTime         │
│  Version 1.0.0          │
│                         │
└─────────────────────────┘
```

#### Components
- Age change with lock icon (requires verification)
- Toggle switches
- Sliders for adjustments
- Destructive action confirmation

#### Adult Verification Dialog
```
┌─────────────────────────┐
│  Parent Verification    │
│                         │
│  What is 7 + 8?         │
│                         │
│  ┌──────────────────┐   │
│  │                  │   │
│  └──────────────────┘   │
│                         │
│  [Cancel]  [Confirm]    │
└─────────────────────────┘
```

## Design System

### Typography by Age Group

#### Ages 3-5
- Headers: 24-28pt, Bold, Sans-serif
- Body: 18-20pt, Regular
- Buttons: 20pt, Bold
- Minimal text, icon-heavy

#### Ages 6-8
- Headers: 22-24pt, Bold
- Body: 16-18pt, Regular
- Buttons: 18pt, Semi-bold
- Balanced text and visuals

#### Ages 9-12
- Headers: 20-22pt, Semi-bold
- Body: 14-16pt, Regular
- Buttons: 16pt, Medium
- More text-based interface

### Color Schemes

#### Ages 3-5
- Primary: Bright, saturated colors
- Background: Light pastels
- Accents: Rainbow palette
- High contrast for readability

#### Ages 6-8
- Primary: Vibrant but balanced
- Background: Soft gradients
- Accents: Complementary colors
- Playful but not overwhelming

#### Ages 9-12
- Primary: Sophisticated colors
- Background: Subtle patterns
- Accents: Muted tones
- More mature aesthetic

### Component Specifications

#### Buttons
- Minimum touch target: 48x48dp
- Border radius: 12-16dp (younger), 8-12dp (older)
- Shadow/elevation for depth
- Pressed state animation

#### Cards
- Corner radius: 16dp
- Elevation: 4-8dp
- Padding: 16dp minimum
- Touch feedback ripple

#### Loading States
- Animated character mascot
- Progress indicators with text
- Fun facts or tips while waiting
- Estimated time remaining

#### Animations
- Page transitions: 300ms
- Button feedback: 150ms
- Page flip: 500ms
- Loading spinner: continuous

### Accessibility

#### Visual
- WCAG AA contrast ratios
- Colorblind-safe palettes
- Clear visual hierarchy
- Focus indicators

#### Interaction
- Large touch targets
- Clear navigation paths
- Consistent gestures
- Undo capabilities

#### Content
- Age-appropriate language
- Visual instructions
- Audio feedback (optional)
- Help tooltips

## Error States

### Network Error
```
┌─────────────────────────┐
│                         │
│        😔              │
│                         │
│  Oops! No internet      │
│                         │
│  Check your connection  │
│  and try again          │
│                         │
│     [Try Again]         │
│                         │
└─────────────────────────┘
```

### Generation Error
```
┌─────────────────────────┐
│                         │
│        🎨              │
│                         │
│  Creating magic...      │
│  taking extra time      │
│                         │
│  [Spinner animation]    │
│                         │
│     [Keep Waiting]      │
│     [Try Different]     │
│                         │
└─────────────────────────┘
```

## Navigation Patterns

### Back Navigation
- Always available except on Age Selection
- Consistent placement (top-left)
- Clear icon (← or back arrow)
- Confirmation on data loss

### Forward Progress
- Clear next/continue buttons
- Progress indicators where applicable
- Auto-advance where appropriate
- Skip options for experienced users

### Bottom Navigation
- Not used in MVP (simple linear flow)
- Future: Quick access to library/settings

---

# Firebase AI Integration

## Overview

TaleTime leverages Firebase AI (Vertex AI) for two critical functions:
1. **Text Generation**: Story content, character names, and narrative elements
2. **Image Generation**: Character images and story scene illustrations using the NanoBanana model

## Critical Requirements

### Character Consistency
**CRITICAL**: The NanoBanana model MUST be used for ALL image generation to ensure character consistency across story pages. This is a non-negotiable requirement for the MVP.

## Firebase Setup

### Prerequisites
```yaml
dependencies:
  firebase_core: ^latest
  firebase_vertexai: ^latest
  firebase_auth: ^latest  # For API authentication
```

### Configuration
```dart
// lib/core/config/firebase_config.dart
class FirebaseConfig {
  static const String projectId = 'taletime-project';
  static const String apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String appId = String.fromEnvironment('FIREBASE_APP_ID');

  // Vertex AI specific
  static const String location = 'us-central1';
  static const String imageModel = 'imagen-3.0-generate-001'; // NanoBanana
  static const String textModel = 'gemini-1.5-flash';
}
```

## Service Architecture

### Firebase AI Service
```dart
// lib/core/services/firebase_ai_service.dart
class FirebaseAIService {
  late final VertexAI _vertexAI;
  late final GenerativeModel _textModel;
  late final ImageGenerationModel _imageModel;

  Future<void> initialize() async {
    await Firebase.initializeApp();

    _vertexAI = VertexAI.instance;

    _textModel = _vertexAI.generativeModel(
      model: FirebaseConfig.textModel,
      generationConfig: GenerationConfig(
        temperature: 0.8,
        maxOutputTokens: 500,
      ),
    );

    _imageModel = _vertexAI.imageGenerationModel(
      model: FirebaseConfig.imageModel,
    );
  }
}
```

## Text Generation API

### Story Content Generation
```dart
class StoryContentGenerator {
  final FirebaseAIService _aiService;

  Future<String> generateStoryPage({
    required StoryContext context,
    required int pageNumber,
    required AgeGroup ageGroup,
    String? previousChoice,
  }) async {
    final prompt = _buildStoryPrompt(
      context: context,
      pageNumber: pageNumber,
      ageGroup: ageGroup,
      previousChoice: previousChoice,
    );

    final response = await _aiService.generateText(prompt);
    return _filterContent(response, ageGroup);
  }

  String _buildStoryPrompt({
    required StoryContext context,
    required int pageNumber,
    required AgeGroup ageGroup,
    String? previousChoice,
  }) {
    return '''
    Generate page $pageNumber of a children's story with these parameters:

    Character: ${context.character.name}, a ${context.character.type}
    Character Traits: ${context.character.traits.join(', ')}
    Setting: ${context.setting.name}
    Story Theme: ${context.storyTemplate}
    Age Group: ${ageGroup.label} (${ageGroup.minAge}-${ageGroup.maxAge} years)

    ${previousChoice != null ? 'Previous choice: $previousChoice' : ''}

    Requirements:
    - Use age-appropriate vocabulary for ${ageGroup.label}
    - Keep content between 3-5 sentences
    - Include the character's name naturally
    - Maintain story continuity
    - End with a hook for the next page
    - Avoid scary or inappropriate content

    Output only the story text, no formatting or metadata.
    ''';
  }
}
```

### Character Name Generation
```dart
Future<List<String>> generateCharacterNames({
  required CharacterType type,
  required List<String> traits,
  required AgeGroup ageGroup,
}) async {
  final prompt = '''
  Generate 5 creative names for a ${type.name} character with these traits:
  ${traits.join(', ')}

  Requirements:
  - Age-appropriate for ${ageGroup.label}
  - Easy to pronounce
  - Fun and memorable
  - Match the character type

  Output as a comma-separated list.
  ''';

  final response = await _aiService.generateText(prompt);
  return response.split(',').map((e) => e.trim()).toList();
}
```

### Story Event Generation
```dart
Future<StoryEvent> generateStoryEvent({
  required StoryContext context,
  required int currentPage,
  required AgeGroup ageGroup,
}) async {
  final prompt = '''
  Create a decision point for a children's story:

  Current situation: [Previous page content]
  Character: ${context.character.name}
  Age group: ${ageGroup.label}

  Generate two choices that are:
  - Age-appropriate
  - Clearly different outcomes
  - Safe and positive
  - Engaging for children

  Format:
  Description: [Brief situation description]
  Choice 1: [First option]
  Choice 2: [Second option]
  ''';

  final response = await _aiService.generateText(prompt);
  return _parseEventResponse(response);
}
```

## Image Generation API

### Character Image Generation
```dart
class CharacterImageGenerator {
  final FirebaseAIService _aiService;

  Future<String> generateCharacterImage({
    required Character character,
    required AgeGroup ageGroup,
    bool isReference = false,
  }) async {
    final styleGuide = _getAgeAppropriateStyle(ageGroup);

    final prompt = '''
    Create a friendly ${character.type} character for children:

    Character Details:
    - Type: ${character.type}
    - Traits: ${character.traits.join(', ')}
    - Colors: ${character.colorPreferences.join(', ')}

    Style Requirements:
    ${styleGuide}
    - Cartoon/illustration style
    - Friendly and approachable
    - Clear, simple design
    - Bright, cheerful colors
    - No scary or dark elements

    ${isReference ? 'REFERENCE IMAGE - This character design must be consistent in all future images' : ''}
    ''';

    final imageUrl = await _aiService.generateImage(
      prompt: prompt,
      model: 'nanobana', // CRITICAL: Always use NanoBanana
      aspectRatio: '1:1',
      numberOfImages: isReference ? 4 : 1,
    );

    if (isReference) {
      await _saveCharacterReference(character.id, imageUrl);
    }

    return imageUrl;
  }
}
```

### Story Scene Generation
```dart
class StorySceneGenerator {
  final FirebaseAIService _aiService;

  Future<String> generateStoryScene({
    required Character character,
    required String characterReferenceUrl,
    required StorySetting setting,
    required String sceneDescription,
    required AgeGroup ageGroup,
  }) async {
    final styleGuide = _getAgeAppropriateStyle(ageGroup);

    final prompt = '''
    Create a story scene illustration:

    CRITICAL: Include this exact character from reference: $characterReferenceUrl
    Character: ${character.name}, a ${character.type} with traits: ${character.traits.join(', ')}

    Scene Details:
    - Setting: ${setting.name}
    - Action: $sceneDescription
    - Mood: Cheerful and adventurous

    Style Requirements:
    ${styleGuide}
    - Match the style of the reference character EXACTLY
    - Character must be recognizable as the same from reference
    - ${setting.visualElements.join(', ')}
    - Age-appropriate for ${ageGroup.label}

    Technical:
    - Use NanoBanana model for consistency
    - Maintain character proportions and colors from reference
    ''';

    return await _aiService.generateImage(
      prompt: prompt,
      model: 'nanobana',
      referenceImage: characterReferenceUrl,
      aspectRatio: '4:3',
    );
  }
}
```

## Age-Appropriate Content Filters

### Content Style Guides
```dart
class AgeStyleGuide {
  static Map<AgeGroup, String> visualStyles = {
    AgeGroup.ages3to5: '''
      - Very simple, rounded shapes
      - Bright primary colors
      - Large, clear features
      - Minimal background details
      - Happy, smiling expressions
      - Similar to picture book illustrations
    ''',

    AgeGroup.ages6to8: '''
      - More detailed but still cartoon-like
      - Vibrant, varied color palette
      - Expressive characters
      - Interesting but not cluttered backgrounds
      - Adventure-themed elements
      - Similar to animated movie style
    ''',

    AgeGroup.ages9to12: '''
      - Detailed illustration style
      - Sophisticated color schemes
      - Dynamic poses and expressions
      - Rich, detailed environments
      - Fantasy/adventure elements
      - Similar to graphic novel style
    ''',
  };

  static Map<AgeGroup, String> contentFilters = {
    AgeGroup.ages3to5: '''
      - No scary elements
      - No violence or conflict
      - No complex emotions
      - Focus on friendship and kindness
      - Simple cause and effect
    ''',

    AgeGroup.ages6to8: '''
      - Mild challenges allowed
      - No real danger
      - Light conflict resolution
      - Themes of bravery and friendship
      - Simple moral lessons
    ''',

    AgeGroup.ages9to12: '''
      - Adventure and mystery allowed
      - Manageable challenges
      - No graphic content
      - Themes of growth and responsibility
      - Complex problem-solving
    ''',
  };
}
```

## Prompt Engineering Best Practices

### Character Consistency Checklist
1. Always save character reference image URL
2. Include reference URL in EVERY scene generation
3. Explicitly mention "same character as reference"
4. Include character details in every prompt
5. Use NanoBanana model exclusively

### Safety Constraints
```dart
class SafetyConstraints {
  static const List<String> prohibitedContent = [
    'violence',
    'scary',
    'death',
    'weapons',
    'blood',
    'monsters' // except friendly ones
    'darkness',
    'separation from parents',
  ];

  static const List<String> requiredElements = [
    'child-friendly',
    'positive',
    'educational',
    'safe',
    'appropriate',
  ];
}
```

## Error Handling

### Retry Strategy
```dart
class AIRetryStrategy {
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  Future<T> executeWithRetry<T>(
    Future<T> Function() operation,
  ) async {
    int attempts = 0;

    while (attempts < maxRetries) {
      try {
        return await operation();
      } catch (e) {
        attempts++;
        if (attempts >= maxRetries) {
          throw AIGenerationException(
            'Failed after $maxRetries attempts',
            originalError: e,
          );
        }
        await Future.delayed(retryDelay * attempts);
      }
    }

    throw AIGenerationException('Unexpected error in retry logic');
  }
}
```

### Fallback Content
```dart
class FallbackContent {
  static const Map<String, String> fallbackImages = {
    'character_animal': 'assets/fallback/animal_character.png',
    'character_person': 'assets/fallback/person_character.png',
    'character_mythical': 'assets/fallback/mythical_character.png',
    'character_robot': 'assets/fallback/robot_character.png',
  };

  static const List<String> fallbackNames = [
    'Brave Hero',
    'Happy Friend',
    'Smart Explorer',
    'Kind Helper',
  ];

  static const String fallbackStoryText =
    'The adventure continues with new discoveries ahead...';
}
```

## Performance Optimization

### Caching Strategy
```dart
class AIContentCache {
  final Map<String, CachedContent> _cache = {};

  Future<String> getCachedOrGenerate({
    required String cacheKey,
    required Future<String> Function() generator,
    Duration cacheDuration = const Duration(hours: 1),
  }) async {
    if (_cache.containsKey(cacheKey)) {
      final cached = _cache[cacheKey]!;
      if (cached.isValid) {
        return cached.content;
      }
    }

    final content = await generator();
    _cache[cacheKey] = CachedContent(
      content: content,
      timestamp: DateTime.now(),
      duration: cacheDuration,
    );

    return content;
  }
}
```

### Batch Processing
```dart
class BatchImageGenerator {
  Future<List<String>> generateCharacterVariations({
    required Character character,
    required AgeGroup ageGroup,
    int count = 4,
  }) async {
    // Generate multiple variations in one API call
    final images = await _aiService.generateImages(
      prompt: _buildCharacterPrompt(character, ageGroup),
      model: 'nanobana',
      count: count,
      aspectRatio: '1:1',
    );

    return images;
  }
}
```

## Cost Management

### API Call Optimization
- Cache frequently used content (templates, common phrases)
- Batch similar requests when possible
- Use shorter prompts for simple generations
- Implement client-side content variations

### Rate Limiting
```dart
class RateLimiter {
  static const int maxCallsPerMinute = 10;
  static const int maxCallsPerHour = 100;

  final Queue<DateTime> _callTimestamps = Queue();

  Future<bool> canMakeCall() async {
    _cleanOldTimestamps();

    final now = DateTime.now();
    final minuteCount = _callTimestamps.where(
      (t) => now.difference(t).inMinutes < 1
    ).length;

    final hourCount = _callTimestamps.where(
      (t) => now.difference(t).inHours < 1
    ).length;

    return minuteCount < maxCallsPerMinute &&
           hourCount < maxCallsPerHour;
  }

  void recordCall() {
    _callTimestamps.add(DateTime.now());
  }
}
```

## Testing Strategy

### Mock AI Service
```dart
class MockFirebaseAIService implements FirebaseAIService {
  @override
  Future<String> generateText(String prompt) async {
    await Future.delayed(Duration(seconds: 1));
    return 'Mock story content for testing...';
  }

  @override
  Future<String> generateImage(ImageGenerationRequest request) async {
    await Future.delayed(Duration(seconds: 2));
    return 'https://placeholder.com/image.jpg';
  }
}
```

### Integration Testing
- Test character consistency across multiple generations
- Verify age-appropriate content filtering
- Test error handling and retries
- Validate caching behavior
- Check rate limiting functionality

## Monitoring and Analytics

### Metrics to Track
- Average generation time per content type
- Success/failure rates
- Retry counts
- Cache hit rates
- API costs per user session

### Logging
```dart
class AIServiceLogger {
  void logGeneration({
    required String type,
    required Duration duration,
    required bool success,
    String? error,
  }) {
    final log = {
      'type': type,
      'duration_ms': duration.inMilliseconds,
      'success': success,
      'error': error,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // Send to analytics service
    Analytics.track('ai_generation', log);
  }
}
```