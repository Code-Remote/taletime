# Screen Brick

A Mason brick that generates a new screen (with Cubit, State, and Event) within an existing feature following BLoC/Clean Architecture patterns.

## Description

This brick creates a complete screen structure within an existing feature, including:
- Screen widget with BlocProvider and BlocPresentationListener
- Cubit with BlocPresentationMixin for event handling
- State class with copyWith pattern and Equatable
- Event sealed class for presentation events

## Usage

```bash
mason make screen
```

You will be prompted for:
1. **feature_name**: The name of the existing feature where this screen will be placed (e.g., user, product, search)
2. **screen_name**: The name of the screen to create (e.g., profile, settings, detail)
3. **package_name**: The name of your Flutter package (from pubspec.yaml)

## Example

If you run:
```bash
mason make screen --feature_name user --screen_name profile --package_name luieraanbiedingen
```

This will generate the following files in `lib/features/user/presentation/`:
- `profile_screen.dart` - The main screen widget
- `profile_cubit.dart` - The Cubit for business logic
- `profile_state.dart` - The state class
- `profile_event.dart` - The event classes for presentation events

## Generated Structure

```
lib/
  features/
    [feature_name]/
      presentation/
        [screen_name]_screen.dart
        [screen_name]_cubit.dart
        [screen_name]_state.dart
        [screen_name]_event.dart
```

## Features

### Screen Widget
- Provides the Cubit via BlocProvider
- Uses BlocPresentationListener for handling one-time events
- Uses BlocBuilder for rebuilding UI based on state changes
- Includes example event handling with SnackBar

### Cubit
- Extends Cubit with BlocPresentationMixin
- Automatically includes reference to the feature's repository
- Ready for adding business logic methods

### State
- Immutable state class with Equatable
- copyWith pattern for state updates
- TODO comments for adding state properties

### Event
- Sealed class for exhaustive pattern matching
- Example event included
- Used for navigation and side effects

## Prerequisites

The brick assumes:
1. An existing feature with the specified name exists in `lib/features/`
2. The feature has a domain layer with:
   - `entities/[feature_name].dart`
   - `repositories/[feature_name]_repository.dart`
3. Your project uses the following dependencies:
   - flutter_bloc
   - bloc_presentation
   - equatable
4. You have a BlocFactory configured in `lib/core/di/bloc_factory.dart`

## Customization

After generation, you'll need to:

### 1. Register the Cubit in Dependency Injection

Add the new Cubit to `lib/features/[feature_name]/[feature_name]_dependencies.dart`:

```dart
import 'package:{{package_name.snakeCase()}}/features/[feature_name]/presentation/[screen_name]/[screen_name]_cubit.dart';

final [feature_name]FeatureProvider = [
  // ... existing providers

  // Register the new screen cubit
  [screen_name.pascalCase()]Cubit.provider,
];

extension [screen_name.pascalCase()]CubitProvider on ProviderContainer {
  [screen_name.pascalCase()]Cubit get [screen_name.camelCase()]Cubit => read([screen_name.pascalCase()]Cubit.provider);
}
```

Or if using GetIt/service locator pattern:

```dart
import 'package:{{package_name.snakeCase()}}/features/[feature_name]/presentation/[screen_name]/[screen_name]_cubit.dart';

void setup[feature_name.pascalCase()]Dependencies() {
  // ... existing registrations

  // Register the new screen cubit
  getIt.registerSingleton<[screen_name.pascalCase()]Cubit>(
    [screen_name.pascalCase()]Cubit(
      repository: getIt<[feature_name.pascalCase()]Repository>(),
    ),
  );
}
```

### 2. Implement State Properties

Add the specific state properties needed for your screen in `[screen_name]_state.dart`:

```dart
class {{screen_name.pascalCase()}}State extends Equatable {
  const {{screen_name.pascalCase()}}State({
    this.isLoading = false,
    this.items = const [],
    this.exception,
  });

  final bool isLoading;
  final List<Item> items;
  final AppException? exception;

  {{screen_name.pascalCase()}}State copyWith({
    bool? isLoading,
    List<Item>? items,
    AppException? exception,
  }) {
    return {{screen_name.pascalCase()}}State(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      exception: exception ?? this.exception,
    );
  }

  @override
  List<Object?> get props => [isLoading, items, exception];
}
```

### 3. Add Cubit Methods

Implement business logic methods in `[screen_name]_cubit.dart`:

```dart
Future<void> loadData() async {
  emit(state.copyWith(isLoading: true));
  try {
    final items = await _repository.fetchItems();
    emit(state.copyWith(isLoading: false, items: items));
  } on AppException catch (e) {
    emit(state.copyWith(isLoading: false, exception: e));
  }
}
```

### 4. Define Presentation Events

Add specific events for your screen in `[screen_name]_event.dart`:

```dart
sealed class {{screen_name.pascalCase()}}Event {
  const {{screen_name.pascalCase()}}Event();
}

class {{screen_name.pascalCase()}}DataLoaded extends {{screen_name.pascalCase()}}Event {
  const {{screen_name.pascalCase()}}DataLoaded();
}

class {{screen_name.pascalCase()}}SavedSuccessfully extends {{screen_name.pascalCase()}}Event {
  const {{screen_name.pascalCase()}}SavedSuccessfully();
}
```

### 5. Update Screen UI

Update `[screen_name]_screen.dart` with your actual UI:

```dart
body: BlocBuilder<{{screen_name.pascalCase()}}Cubit, {{screen_name.pascalCase()}}State>(
  builder: (context, state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.exception != null) {
      return Center(child: Text('Error: ${state.exception}'));
    }

    return ListView.builder(
      itemCount: state.items.length,
      itemBuilder: (context, index) {
        return ListTile(title: Text(state.items[index].name));
      },
    );
  },
),
```

## Notes

- The generated Cubit automatically references the feature's existing repository
- The screen uses the feature's existing entity classes
- Follow the same patterns and conventions as your main feature brick
- The generated code has TODO comments to guide implementation