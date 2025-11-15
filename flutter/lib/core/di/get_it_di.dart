import 'package:get_it/get_it.dart' hide FactoryFunc, DisposingFunc;
import 'package:taletime/core/di/di_registrar.dart';

/// Concrete implementation of the dependency injection system using the GetIt package.
///
/// GetItDI wraps the GetIt service locator to provide a clean, abstracted interface
/// for dependency injection throughout the application. This implementation allows
/// the app to potentially switch DI containers in the future without affecting
/// the rest of the codebase.
///
/// Key features:
/// - Implements all DIRegistrar methods using GetIt's functionality
/// - Maintains a singleton instance of GetIt internally
/// - Supports all registration patterns: factories, singletons, lazy singletons
/// - Handles parameterized factories for runtime dependency creation
/// - Provides automatic disposal of singletons with cleanup callbacks
///
/// Implementation details:
/// - Uses GetIt.instance as the underlying container
/// - Maps DIRegistrar methods to corresponding GetIt methods
/// - Hides GetIt-specific APIs behind the standard DI interface
/// - Supports named instances for multiple registrations of the same type
///
/// Registration examples:
/// ```dart
/// // Factory registration
/// di.registerFactory<MyCubit>(() => MyCubit(repository: di()));
///
/// // Singleton with disposal
/// di.registerSingleton<Database>(
///   Database(),
///   disposingFunc: (db) async => await db.close(),
/// );
///
/// // Lazy singleton
/// di.registerLazySingleton<ApiClient>(() => ApiClient(baseUrl: config.apiUrl));
///
/// // Parameterized factory
/// di.registerFactoryWithParam<UserCubit, String>(
///   (userId) => UserCubit(userId: userId, repo: di()),
/// );
/// ```
///
/// This class should only be instantiated once at app startup and used
/// throughout the application lifecycle. It's the bridge between our clean
/// architecture's DI abstraction and the concrete GetIt implementation.

class GetItDI implements DIRegistrar {
  final GetIt _getIt = GetIt.instance;

  @override
  T call<T extends Object>({String? instanceName}) => get(instanceName: instanceName);

  @override
  T get<T extends Object>({String? instanceName}) => _getIt.get(instanceName: instanceName);

  @override
  T getWithParam<T extends Object, P>(P param, {String? instanceName}) =>
      _getIt.get(instanceName: instanceName, param1: param);

  @override
  void registerFactory<T extends Object>(FactoryFunc<T> factoryFunc, {String? instanceName}) {
    _getIt.registerFactory(factoryFunc, instanceName: instanceName);
  }

  @override
  void registerFactoryWithParam<T extends Object, P>(
    FactoryWithParamFunc<T, P> factoryWithParamFunc, {
    String? instanceName,
  }) {
    _getIt.registerFactoryParam<T, P, void>((p, _) => factoryWithParamFunc(p), instanceName: instanceName);
  }

  @override
  void registerSingleton<T extends Object>(T instance, {String? instanceName, DisposingFunc<T>? disposingFunc}) {
    _getIt.registerSingleton(instance, instanceName: instanceName, dispose: disposingFunc);
  }

  @override
  void registerLazySingleton<T extends Object>(
    FactoryFunc<T> factoryFunc, {
    String? instanceName,
    DisposingFunc<T>? disposingFunc,
  }) {
    _getIt.registerLazySingleton(factoryFunc, instanceName: instanceName, dispose: disposingFunc);
  }

  @override
  void registerSingletonAsync<T extends Object>(
    Future<T> Function() factoryFunc, {
    String? instanceName,
    DisposingFunc<T>? disposingFunc,
  }) {
    _getIt.registerSingletonAsync(factoryFunc, instanceName: instanceName, dispose: disposingFunc);
  }

  @override
  Future<void> isReady<T extends Object>({String? instanceName}) {
    return _getIt.isReady<T>(instanceName: instanceName);
  }

  /// Resets the entire DI container.
  ///
  /// This will dispose of all registered singletons (calling their dispose callbacks)
  /// and clear all registrations. After calling this, the DI container will be empty
  /// and need to be re-initialized.
  ///
  /// **Developer feature**: This is typically only used in debug mode when clearing
  /// all local data and wanting to reset the entire app state.
  ///
  /// Usage:
  /// ```dart
  /// await di.reset();
  /// await _initializeDependencies(di); // Re-register all dependencies
  /// ```
  Future<void> reset() async {
    await _getIt.reset();
  }
}
