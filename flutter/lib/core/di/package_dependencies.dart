import 'package:taletime/core/di/di_registrar.dart';

/// Base class for modular dependency registration in the application.
///
/// PackageDependencies provides a structured way to organize dependency injection
/// registration across different modules or features of the application. Each module
/// implements this abstract class to register its own dependencies, promoting
/// modularity and separation of concerns.
///
/// Key concepts:
/// - **Modular registration**: Each feature/package registers its own dependencies
/// - **Two-phase initialization**: Registration followed by post-registration setup
/// - **Hierarchical structure**: Modules can compose other modules
/// - **Async support**: Both phases support asynchronous operations
///
/// Methods:
///
/// 1. **register**: Primary registration phase
///    - Called during app initialization
///    - Registers all dependencies for the module
///    - Can be async for dependencies that need initialization
///    - Order matters: dependencies must be registered before use
///
/// 2. **runPostRegistrationActions**: Secondary initialization phase
///    - Called after ALL modules have completed registration
///    - Guarantees all dependencies are available
///    - Used for cross-module initialization
///    - Only called for root-level modules (not nested ones)
///
/// Example implementation:
/// ```dart
/// class FeatureDependencies extends PackageDependencies {
///   @override
///   Future<void> register(DIRegistrar di) async {
///     // Register repositories
///     di.registerLazySingleton<FeatureRepository>(
///       () => FeatureRepositoryImpl(di()),
///     );
///
///     // Register cubits
///     di.registerFactory<FeatureCubit>(
///       () => FeatureCubit(repository: di()),
///     );
///   }
///
///   @override
///   Future<void> runPostRegistrationActions(DIRegistrar di) async {
///     // Initialize feature with dependencies from other modules
///     final authService = di<AuthService>(); // From auth module
///     await di<FeatureRepository>().initialize(authService);
///   }
/// }
/// ```
///
/// Best practices:
/// - Keep modules focused on a single feature or layer
/// - Avoid circular dependencies between modules
/// - Use lazy singletons for heavy objects
/// - Document cross-module dependencies clearly
abstract class PackageDependencies {
  Future<void> register(DIRegistrar di);

  /// This method can be used to initialize dependencies or do other additional actions at the
  /// point of time when all the app dependencies have been registered already, but the app has not
  /// finished initialization yet.
  ///
  /// For example, one package may have dependencies on the types from another package, but those
  /// types may be registered by [register] method at a later stage. Overriding this method allows
  /// to rely that some asynchronous action has completed before the app is started and available
  /// for use.
  ///
  /// Please note that this method is invoked only for the package that are in the registration root.
  /// The packages which encapsulate more packages are responsible to invoke this method on the
  /// packages encapsulated in them.
  Future<void> runPostRegistrationActions(DIRegistrar di) => Future.value();
}
