# Feature Brick

A Mason brick template for generating Clean Architecture features with BLoC/Cubit state management.

## Overview

This brick generates a complete feature following the Clean Architecture pattern with:

- **Domain Layer**: Entities, repositories (interfaces), and exceptions
- **Data Layer**: Models, data sources (remote & optional local), and repository implementations
- **Presentation Layer**: Cubit, state, events, and screen
- **Dependency Injection**: Feature dependencies setup

## 📚 Implementation Guidelines

After generating a feature with this brick, refer to these focused rulesets:

- **[CUBIT_RULES.md](./CUBIT_RULES.md)** - Implementation patterns for Cubits, states, and events
- **[WIDGET_RULES.md](./WIDGET_RULES.md)** - Widget implementation best practices and critical rules

These guides complement the generated code and cover patterns not handled by the brick.

## Installation

1. Add Mason CLI to your project:
```bash
dart pub global activate mason_cli
```

2. Initialize Mason in your project (if not already done):
```bash
mason init
```

3. Add the brick locally:
```bash
mason add feature --path bricks/feature
```

## Usage

### Basic Usage

Generate a new feature:

```bash
mason make feature
```

You will be prompted for:
- **Feature name**: The name of your feature (e.g., `product`, `order`, `user`)
- **Use local datasource**: Whether to include local data persistence (yes/no)

### Command-line Usage

You can also provide variables directly:

```bash
mason make feature --feature_name product --use_local_datasource true
```

### Example

```bash
$ mason make feature
? What is the name of your feature? product
? Does this feature need local data persistence? (y/N) y
```

This generates:

```
lib/features/product/
├── product_dependencies.dart
├── domain/
│   ├── entities/
│   │   └── product.dart
│   ├── repositories/
│   │   └── product_repository.dart
│   └── exceptions/
│       └── product_exceptions.dart
├── data/
│   ├── models/
│   │   └── product_model.dart
│   ├── datasources/
│   │   ├── product_remote_datasource.dart
│   │   └── product_local_datasource.dart
│   └── repositories/
│       └── product_repository_impl.dart
└── presentation/
    ├── product_cubit.dart
    ├── product_state.dart
    ├── product_event.dart
    └── product_screen.dart
```

## Post-Generation Steps

After generating a new feature, you need to:

### 1. Update Entity Properties

Edit the generated entity file and add your properties using **business-appropriate types**:

```dart
// lib/features/product/domain/entities/product.dart
class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.price,        // double - business type
    required this.description,
    required this.createdAt,    // DateTime - business type
  });

  final String id;
  final String name;
  final double price;           // Use proper types for business logic
  final String description;
  final DateTime createdAt;     // Use DateTime, not String

  @override
  List<Object?> get props => [id, name, price, description, createdAt];
}
```

### 2. Update Model with JSON Mapping

Update the model **separately** from entity. Model can have different types and extra API fields:

```dart
// lib/features/product/data/models/product_model.dart
class ProductModel {  // NO extends - completely separate!
  const ProductModel({
    required this.id,
    required this.name,
    required this.price,        // String - as received from API
    required this.description,
    required this.createdAt,    // String - as received from API
    this.apiVersion,            // API-specific field
  });

  final String id;
  final String name;
  final String price;           // Keep as String from API
  final String description;
  final String createdAt;       // Keep as String from API
  final String? apiVersion;     // Extra field not in entity

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      price: json['price'] as String,          // Keep as received
      description: json['description'] as String,
      createdAt: json['created_at'] as String, // Keep as received
      apiVersion: json['api_version'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'created_at': createdAt,
      if (apiVersion != null) 'api_version': apiVersion,
    };
  }

  // Convert to entity with type conversions
  Product toEntity() {
    return Product(
      id: id,
      name: name,
      price: double.parse(price),           // String → double
      description: description,
      createdAt: DateTime.parse(createdAt), // String → DateTime
      // Note: apiVersion not passed to entity
    );
  }

  // Create from entity with reverse conversions
  static ProductModel fromEntity(Product entity) {
    return ProductModel(
      id: entity.id,
      name: entity.name,
      price: entity.price.toString(),               // double → String
      description: entity.description,
      createdAt: entity.createdAt.toIso8601String(), // DateTime → String
      // apiVersion stays null when creating from entity
    );
  }
}
```

**Key differences:**
- ✅ Model has `String price` and `createdAt`, entity has `double` and `DateTime`
- ✅ Model has `apiVersion` field that entity doesn't have
- ✅ `toEntity()` does type conversions: `String → double`, `String → DateTime`
- ✅ `fromEntity()` does reverse conversions
- ✅ Complete separation - no inheritance!

### 3. Add API Endpoints

Add your API endpoints to `core/services/api/api_endpoints.dart`:

```dart
class ApiEndpoints {
  // ... existing endpoints

  static const String productList = '/products';
  static const String product = '/products';
}
```

### 4. Register Dependencies

Add your feature dependencies to `main.dart`:

```dart
Future<DI> _initializeDependencies() async {
  final di = GetItDI();
  final packages = <PackageDependencies>[
    AppPackageDependencies(),
    // ... other dependencies
    ProductDependencies(), // <-- Add your feature
  ];

  for (final package in packages) {
    await package.register(di);
  }

  return di;
}
```

### 5. Add Routes (if needed)

Add your feature routes to your routing configuration:

```dart
// In your routing file (e.g., app_routes.dart)
static const String product = '/product';

// In your route builder
GoRoute(
  path: AppRoutes.product,
  builder: (context, state) => const ProductScreen(),
),
```

### 6. Update UI Text

Replace TODO comments in the screen with proper translations or text:

```dart
// Use your translation service
translationService.t('product.title')
```

## Architecture Patterns

### Clean Architecture Layers

```
Presentation Layer (UI)
    ↓ (depends on)
Domain Layer (Business Logic & Contracts)
    ↓ (implements)
Data Layer (Data Access & Persistence)
```

### Key Patterns

- **Repository Pattern**: Abstract interface in domain, implementation in data
- **Result Pattern**: Functional error handling (`Result<T, E>`)
- **BLoC/Cubit**: State management with event emission for side effects
- **Dependency Injection**: GetIt-based modular registration
- **Caching Strategy**: In-memory + persistent storage (when using local datasource)
- **Separated Model/Entity**: Complete independence between domain and data layers
- **Part Directives**: Cubit, State, and Event use part/part of for tight coupling

### Cubit/State/Event Structure

The brick generates a cubit with state and event files using **part directives**:

```dart
// [feature]_cubit.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// ... other imports

part '[feature]_state.dart';
part '[feature]_event.dart';

class FeatureCubit extends Cubit<FeatureState>
    with BlocPresentationMixin<FeatureState, FeatureEvent> {
  FeatureCubit({
    required FeatureRepository repository,  // Named params
  }) : _repository = repository,            // Private field
       super(const FeatureState(isLoading: true));

  final FeatureRepository _repository;  // Repositories are private

  void handleSomeTap() {  // Action-oriented method names
    // Use result.isSuccess / result.isFailure
    // Use safeEmit for states
    // Use safeEmitPresentation for events
  }
}
```

```dart
// [feature]_state.dart
part of '[feature]_cubit.dart';

class FeatureState extends Equatable {  // Extends Equatable
  const FeatureState({
    this.data,
    this.isLoading = false,
    this.hasError = false,
    this.exception,  // AppException, not String
  });

  final Data? data;
  final bool isLoading;
  final bool hasError;
  final AppException? exception;

  FeatureState copyWith({...}) { ... }  // copyWith for updates

  @override
  List<Object?> get props => [...];  // For Equatable
  // NO toString override - use props
}
```

```dart
// [feature]_event.dart
part of '[feature]_cubit.dart';

sealed class FeatureEvent {  // Sealed, NOT Equatable
  const FeatureEvent();
  // No props - events are single-use, no comparison needed
}

class DataLoadedSuccessfully extends FeatureEvent {
  const DataLoadedSuccessfully(this.data);
  final Data data;
  // No props override
}
```

**Key Points:**
- ✅ Use `part`/`part of` directives for tight coupling
- ✅ State extends `Equatable` (needs comparison for rebuilds)
- ✅ Event does NOT extend `Equatable` (single-use, no comparison)
- ✅ Repositories injected as **required named params** → **private fields**
- ✅ Public methods are action-oriented: `handleXTap()`, `handleYSubmit()`
- ✅ Use `safeEmit` for states, `safeEmitPresentation` for events
- ✅ Use `result.isSuccess` / `result.isFailure` (not `result.when()`)

### Model vs Entity: Why Complete Separation?

This brick generates **completely separate** models and entities (NO inheritance). Here's why:

#### ❌ Why NOT `class ProductModel extends Product`?

**Problems with inheritance:**
1. **Type mismatches**: API returns `String "2024-01-24"`, but entity needs `DateTime`
2. **API-specific fields**: API has `metadata`, `_links`, `api_version` that entity shouldn't know about
3. **Business logic pollution**: Entity methods inherited by model unnecessarily
4. **Tight coupling**: Changes in entity ripple to model
5. **Violates Clean Architecture**: Entity becomes part of data layer's inheritance chain

#### ✅ Benefits of Separation

**With separate classes:**
1. **True independence**: Entity has zero knowledge of serialization/API
2. **Type flexibility**: Model uses `String`, entity uses `DateTime`/`double`/enums
3. **API-specific fields**: Model can have fields entity doesn't need
4. **Clear conversion boundary**: `toEntity()` is the single point for type conversions
5. **Strict Clean Architecture**: Domain truly independent of data layer

#### Example of the Difference

```dart
// Domain entity - business types
class Product {
  final DateTime createdAt;  // DateTime for business logic
  final double price;        // double for calculations
}

// Data model - API types
class ProductModel {
  final String createdAt;    // String as received from API
  final String price;        // String as received from API
  final String? apiVersion;  // Extra field entity doesn't need

  Product toEntity() => Product(
    createdAt: DateTime.parse(createdAt),  // Conversion happens here
    price: double.parse(price),
  );
}
```

**The small cost of property duplication is worth the architectural clarity and flexibility.**

### Registration Scopes

- `registerLazySingleton`: Data sources (created on first use, cached)
- `registerSingleton`: Repositories (eager initialization, shared instance)
- `registerFactory`: Cubits (new instance per screen)

## Customization

### Custom Repository Methods

The generated repository includes standard CRUD operations. Add custom methods as needed:

```dart
abstract class ProductRepository {
  // Generated methods
  Future<Result<Product, ProductException>> getProduct(String id);
  Future<Result<List<Product>, AppException>> getProductList();

  // Add custom methods
  Future<Result<List<Product>, AppException>> searchProducts(String query);
  Future<Result<List<Product>, AppException>> getFeaturedProducts();
}
```

### Custom Events

Add more events for your specific use cases:

```dart
sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

// Add custom events
class ProductAddedToCart extends ProductEvent {
  const ProductAddedToCart(this.product);
  final Product product;

  @override
  List<Object?> get props => [product];
}
```

## Best Practices

1. **Separate Model and Entity**: Never make Model extend Entity - keep them completely separate for architectural clarity and flexibility
2. **Keep entities pure**: No serialization logic in domain entities - use business-appropriate types (DateTime, double, enums)
3. **Handle conversions in toEntity()**: All type conversions (String → DateTime, etc.) happen in the model's `toEntity()` method
4. **Use Result pattern**: Avoid try-catch in business logic - use `Result<T, E>` for functional error handling
5. **Sealed exceptions**: Use sealed classes for exhaustive pattern matching and clearer error types
6. **Immutable state**: Use `copyWith` pattern for state updates in Cubit
7. **Separate concerns**: Keep presentation logic in cubit, UI in screen widget
8. **Use safeEmit**: Always use `safeEmit` in cubits to prevent errors during state emission
9. **Event-driven navigation**: Use `safeEmitPresentation` for side effects like navigation or showing dialogs

## Troubleshooting

### Generated files have compilation errors

Make sure your project has:
- `equatable` package
- Result pattern implementation in `core/utils/result.dart`
- `AppException` in `core/exceptions/app_exception.dart`
- `BlocPresentationMixin` in `core/presentation/bloc/bloc_presentation_mixin.dart`

### Dependency injection fails

Ensure:
- Dependencies are registered in the correct order in `main.dart`
- All required dependencies are registered (ApiClient, LocalStorageService, etc.)
- You're using the correct registration scope (singleton vs factory)

### Local datasource not generated

Make sure you answered "yes" to the local datasource prompt, or use:
```bash
mason make feature --use_local_datasource true
```

## Variables Reference

| Variable | Type | Description | Default |
|----------|------|-------------|---------|
| `feature_name` | string | Name of the feature | (required) |
| `use_local_datasource` | boolean | Include local data persistence | false |

## Mustache Helpers

The brick uses these Mustache helpers for naming conventions:

- `{{feature_name.snakeCase()}}` - file/folder names (e.g., `product_model`)
- `{{feature_name.pascalCase()}}` - class names (e.g., `ProductModel`)
- `{{feature_name.camelCase()}}` - variable names (e.g., `productModel`)
- `{{feature_name.titleCase()}}` - UI display (e.g., `Product Model`)
- `{{feature_name.sentenceCase()}}` - descriptions (e.g., `product model`)

## License

This brick is part of the we_compare_luiers project.
