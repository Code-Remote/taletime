# Changelog

All notable changes to the Feature brick will be documented in this file.

## [0.5.0] - 2025-01-24

### 🔥 BREAKING CHANGES

**Complete screen template rewrite for production-ready clean code**

This version significantly improves the generated screen template based on real-world usage feedback.

#### What Changed

**Screen Structure:**
- BlocPresentationListener and BlocBuilder now wrap the Scaffold (enables dynamic AppBar based on state/events)
- Uses modern Dart switch expression pattern for state handling
- Extracted separate private widgets: `_LoadingWidget`, `_ErrorWidget`, `_EmptyWidget`, `_ListView`
- Removed `_getErrorMessage` method (uses `AppException.userMessage` extension instead)
- Removed ALL comments for cleaner generated code

**Before (v0.4.1):**
```dart
Scaffold(
  body: BlocPresentationListener(
    child: BlocBuilder(...),
  ),
)

// Multiple if statements
// _getErrorMessage() method
// Lots of comments
```

**After (v0.5.0):**
```dart
BlocPresentationListener(
  child: BlocBuilder(
    builder: (context, state) {
      return Scaffold(
        body: switch (state) {
          ProductState(isLoading: true, productList: []) => _LoadingWidget(),
          ProductState(hasError: true, productList: []) => _ErrorWidget(...),
          ProductState(productList: []) => _EmptyWidget(),
          ProductState(productList: final list) => Stack(...),
        },
      );
    },
  ),
)
```

### Added

- Private widget classes: `_LoadingWidget`, `_ErrorWidget`, `_EmptyWidget`, `_ListView`
- Modern switch expression for state handling
- Loading overlay pattern with Stack for refresh scenarios
- Uses `AppException.userMessage` extension for error display

### Removed

- ALL comments (cleaner generated code)
- `_getErrorMessage` method (replaced with `AppException.userMessage`)
- Nested if-else chains (replaced with switch expression)
- Commented examples (unnecessary clutter)

### Changed

- **Scaffold now inside BlocBuilder** (allows dynamic AppBar based on state)
- State handling uses pattern matching with switch expressions
- Error widget uses `exception?.userMessage` instead of custom mapping
- All state widgets extracted to separate private classes
- Cleaner, more maintainable structure

### Benefits

1. **Dynamic AppBar**: Can change AppBar title/actions based on state or events
2. **Cleaner code**: No comment clutter to delete
3. **Better patterns**: Switch expressions more readable than if-else
4. **Separation**: Each state condition has its own widget
5. **Less code**: Uses existing AppException extension instead of custom method

## [0.4.1] - 2025-01-24

### Fixed

**Missing imports in screen template:**
- Added `import 'package:we_compare_luiers/core/exceptions/app_exception.dart';`
- Added `import 'package:we_compare_luiers/core/services/translation/translation_service.dart';`
- Added `final translationService = TranslationService();` (with TODO to adjust path)

**Missing patterns from WIDGET_RULES.md:**
- Added loading overlay pattern (Stack with data + loading overlay for refresh scenarios)
- Added commented dialog example in `_handleEvent()` showing error dialog pattern
- Added commented dumb widget extraction example at end of file (`{{feature_name}}ListItem`)

### Changed

- Data state now uses Stack to show both content and loading overlay
- Event handler includes commented dialog example as reference
- File includes complete dumb widget pattern as commented example

## [0.4.0] - 2025-01-24

### Added

- **WIDGET_RULES.md**: Comprehensive widget implementation guidelines
  - Critical rules (NO async, NO services/repos access, error mapping, tear-offs)
  - Widget organization patterns (when to extract, where to put)
  - Dumb widgets pattern with examples
  - Event handling with BlocPresentationListener
  - Complete state handling examples
  - Localization patterns with TranslationService
  - Widget keys usage guidelines

- **Enhanced screen template** with production-ready patterns:
  - `_getErrorMessage()` method for mapping AppException to user-friendly text
  - TranslationService usage throughout (app bar, errors, empty states)
  - Tear-off usage in button callbacks
  - ValueKey for list items
  - Comprehensive documentation comments explaining critical rules
  - TODO comments guiding widget extraction

### Changed

- Screen template now uses `translationService.t()` instead of hardcoded strings
- Error display uses `_getErrorMessage()` pattern instead of `exception?.message`
- Button callbacks prefer tear-offs over lambdas where possible
- Added detailed class-level documentation explaining widget rules

### Documentation

- Added reference to CUBIT_RULES.md and WIDGET_RULES.md in README
- Complete examples showing error handling, localization, and event handling

## [0.3.0] - 2025-01-24

### 🔥 BREAKING CHANGES

**Cubit/State/Event now use part directives instead of separate imports**

This change improves code organization and enforces tight coupling between cubit and its state/event files.

#### What Changed

**Before (v0.2.0):**
```dart
// Separate files with imports
// [feature]_cubit.dart
import 'package:we_compare_luiers/.../[feature]_state.dart';
import 'package:we_compare_luiers/.../[feature]_event.dart';

// [feature]_state.dart
import 'package:equatable/equatable.dart';
class FeatureState extends Equatable { ... }

// [feature]_event.dart
import 'package:equatable/equatable.dart';
sealed class FeatureEvent extends Equatable { ... }
```

**After (v0.3.0):**
```dart
// Using part directives
// [feature]_cubit.dart
import 'package:equatable/equatable.dart';  // Shared imports here
part '[feature]_state.dart';
part '[feature]_event.dart';

// [feature]_state.dart
part of '[feature]_cubit.dart';
class FeatureState extends Equatable { ... }

// [feature]_event.dart
part of '[feature]_cubit.dart';
sealed class FeatureEvent { ... }  // NO Equatable
```

### Changed

- **Cubit file**: Now uses `part` directives instead of imports for state/event
- **State file**: Uses `part of` directive instead of imports
- **Event file**: Uses `part of` directive instead of imports
- **Event class**: No longer extends Equatable (events are single-use, no comparison needed)
- **Cubit constructor**: Already used required named params with private fields (documented clearly now)

### Added

- Comprehensive documentation section on Cubit/State/Event structure
- Examples showing part directive usage
- Clear explanation of why Events don't need Equatable
- Documentation of private repository field pattern

### Why These Changes

1. **Part directives**: Enforces that state and event are tightly coupled to cubit
2. **No Equatable for Events**: Events are single-use presentation events, no need for comparison
3. **Private repositories**: Encapsulation - repositories shouldn't be publicly accessible
4. **Named parameters**: Better readability and IDE support for dependency injection

## [0.2.0] - 2025-01-24

### 🔥 BREAKING CHANGES

**Model no longer extends Entity - complete separation implemented**

This is a significant architectural change that improves Clean Architecture compliance and flexibility.

#### What Changed

- **Before**: `class ProductModel extends Product { ... }`
- **After**: `class ProductModel { ... }` (completely separate)

#### Why This Change

1. **True Clean Architecture**: Domain entities are now completely independent of data layer
2. **Type flexibility**: Model can use `String` for dates/numbers, Entity uses `DateTime`/`double`
3. **API-specific fields**: Model can have metadata/timestamps that Entity doesn't need
4. **No inheritance complications**: Eliminates issues with property conflicts and type mismatches
5. **Clearer conversion boundary**: All type conversions happen explicitly in `toEntity()`

#### Migration Guide

If you generated features with v0.1.0, update your models:

```dart
// OLD (v0.1.0) - Don't use this
class ProductModel extends Product {
  const ProductModel({required super.id});
}

// NEW (v0.2.0) - Use this instead
class ProductModel {
  const ProductModel({required this.id});

  final String id;  // Declare properties explicitly

  Product toEntity() => Product(id: id);  // Explicit conversion
  static ProductModel fromEntity(Product e) => ProductModel(id: e.id);
}
```

### Added

- Comprehensive TODO comments in model template for API-specific fields
- Examples of type conversions in `toEntity()` and `fromEntity()` methods
- Warning comments in entity template about keeping it pure
- Detailed documentation section explaining Model vs Entity separation
- Best practices emphasizing separation over inheritance

### Changed

- Model template no longer extends Entity
- Model properties declared explicitly (not using `super`)
- Enhanced documentation with real-world examples of type differences
- Updated README with detailed Model/Entity separation explanation
- Improved best practices section prioritizing architectural clarity

### Improved

- Better TODO comments with concrete examples
- Clearer guidance on when to use different types in Model vs Entity
- More explicit conversion methods with type handling examples

## [0.1.0] - 2025-01-24

### Added
- Initial release of the Feature brick
- Domain layer templates (entities, repositories, exceptions)
- Data layer templates (models, remote datasource, optional local datasource, repository implementation)
- Presentation layer templates (cubit, state, event, screen)
- Dependency injection setup template
- Support for local datasource option
- Comprehensive documentation and usage examples

### Features
- Clean Architecture structure
- BLoC/Cubit state management
- Result pattern for error handling
- Sealed exceptions
- Dependency injection with GetIt
- Optional local caching support
- Event-driven navigation with BlocPresentationMixin

### Templates Include
- Entity with Equatable
- Repository interface with CRUD operations
- Model with JSON serialization
- Remote datasource with API integration
- Local datasource with dual caching (optional)
- Repository implementation
- Cubit with state management
- Immutable state with copyWith pattern
- Events for navigation/side effects
- Screen with BlocProvider and BlocBuilder
- Dependencies registration file

### Documentation
- Comprehensive README with usage instructions
- Post-generation steps guide
- Architecture patterns explanation
- Customization examples
- Best practices
- Troubleshooting guide
