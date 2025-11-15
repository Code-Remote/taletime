import 'dart:async';
import 'package:taletime/core/di/di_interface.dart';

/// Extended dependency injection interface that includes both retrieval and registration capabilities.
///
/// DIRegistrar extends the basic DI interface with methods for registering dependencies,
/// making it the complete interface for dependency injection container implementations.
/// This interface is intentionally restricted to be used only by PackageDependencies
/// modules and the DI implementation itself, maintaining proper encapsulation.
///
/// Type definitions:
/// - `FactoryFunc<T>`: Creates a new instance of T each time it's requested
/// - `FactoryWithParamFunc<T, P>`: Creates instances of T using parameter P
/// - `DisposingFunc<T>`: Cleanup function called when singleton is disposed
///
/// Registration methods:
///
/// 1. **registerFactory**: Registers a factory that creates new instances
///    - Creates a fresh instance on each request
///    - Useful for stateful objects or those with short lifecycles
///    - Example: Cubits, view models, use case classes
///
/// 2. **registerFactoryWithParam**: Registers a parameterized factory
///    - Creates instances based on runtime parameters
///    - Essential for objects that need initialization data
///    - Example: Detail screens that need an ID
///
/// 3. **registerSingleton**: Registers an eagerly created singleton
///    - Instance is created immediately upon registration
///    - Same instance returned for all requests
///    - Supports disposal callbacks for cleanup
///    - Example: Services initialized at app startup
///
/// 4. **registerLazySingleton**: Registers a lazily created singleton
///    - Instance created on first request, then cached
///    - Improves startup performance for heavy objects
///    - Supports disposal callbacks for cleanup
///    - Example: Database connections, API clients
///
/// 5. **registerSingletonAsync**: Registers an asynchronously created singleton
///    - Factory returns a Future that creates the instance
///    - Instance creation may involve async operations (I/O, network, storage)
///    - Use isReady() to await instance readiness before using
///    - Same instance returned for all requests once ready
///    - Example: Data sources that load from storage, services requiring async init
///
/// Waiting methods:
///
/// 1. **isReady**: Waits for a specific async singleton to be ready
///    - Returns a Future that completes when the async singleton is initialized
///    - Must be called after registerSingletonAsync
///    - Use before accessing dependencies that require the async singleton
///
/// Architectural notes:
/// - Only PackageDependencies implementations should use this interface
/// - Application code should use the DI interface for retrieval only
/// - Proper use ensures dependencies flow in the correct direction
/// - Disposal functions enable proper resource cleanup
typedef FactoryFunc<T> = T Function();
typedef FactoryWithParamFunc<T, P> = T Function(P param);
typedef DisposingFunc<T> = FutureOr<void> Function(T instance);

/// This interface must be exposed only to [ModuleDependencies] and the actual
/// implementation of the DI abstraction, the rest should just use [DI]
/// interface.
abstract interface class DIRegistrar implements DI {
  void registerFactory<T extends Object>(FactoryFunc<T> factoryFunc, {String? instanceName});

  void registerFactoryWithParam<T extends Object, P1>(FactoryWithParamFunc<T, P1> factoryFunc, {String? instanceName});

  void registerSingleton<T extends Object>(T instance, {String? instanceName, DisposingFunc<T>? disposingFunc});

  void registerLazySingleton<T extends Object>(
    FactoryFunc<T> factoryFunc, {
    String? instanceName,
    DisposingFunc<T>? disposingFunc,
  });

  void registerSingletonAsync<T extends Object>(
    Future<T> Function() factoryFunc, {
    String? instanceName,
    DisposingFunc<T>? disposingFunc,
  });

  Future<void> isReady<T extends Object>({String? instanceName});
}
