/// Core dependency injection interface that defines the contract for retrieving dependencies.
///
/// This interface abstracts the dependency injection implementation, allowing the application
/// to use any DI container (currently GetIt) without coupling to a specific implementation.
/// It provides a minimal API surface for dependency resolution while hiding registration
/// and configuration details.
///
/// Key design principles:
/// - Interface segregation: Only exposes retrieval methods, not registration
/// - Implementation agnostic: Can be backed by any DI container
/// - Type safety: All methods use generic constraints to ensure type safety
/// - Named instances: Supports multiple registrations of the same type
///
/// Methods:
/// - `call()`: Provides a convenient operator overload for dependency retrieval
/// - `get()`: Standard method for retrieving dependencies
/// - `getWithParam()`: Retrieves factory-created instances that require parameters
///
/// Usage examples:
/// ```dart
/// // Using call operator
/// final service = di<MyService>();
///
/// // Using get method
/// final repository = di.get<UserRepository>();
///
/// // Using named instance
/// final primaryDb = di.get<Database>(instanceName: 'primary');
///
/// // Using parameterized factory
/// final viewModel = di.getWithParam<UserViewModel, String>(userId);
/// ```
///
/// This interface is implemented by DIRegistrar and used throughout the application
/// for dependency resolution. Widgets access dependencies through BlocFactory rather
/// than using this interface directly, maintaining proper architectural boundaries.
abstract interface class DI {
  T call<T extends Object>({String? instanceName});

  T get<T extends Object>({String? instanceName});

  T getWithParam<T extends Object, P>(P param, {String? instanceName});
}
