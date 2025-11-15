import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';

/// Base interface for all use cases in the application.
///
/// A use case represents a single business operation or user action.
/// It encapsulates the business logic and coordinates data flow between
/// the presentation and data layers.
///
/// Type parameters:
/// - `T`: The type of data returned on success
/// - `P`: The type of parameters required to execute the use case
///
/// Example:
/// ```dart
/// class GetUserProfile implements UseCase<User, String> {
///   final UserRepository repository;
///
///   GetUserProfile(this.repository);
///
///   @override
///   Future<Result<User, AppException>> call(String userId) {
///     return repository.getUserById(userId);
///   }
/// }
/// ```
abstract class UseCase<T, P> {
  /// Executes the use case with the given parameters.
  ///
  /// Returns a [Result] containing either the success value of type [T]
  /// or an [AppException] on failure.
  Future<Result<T, AppException>> call(P params);
}

/// Base interface for use cases that don't require parameters.
///
/// Example:
/// ```dart
/// class GetCurrentUser implements NoParamsUseCase<User> {
///   final UserRepository repository;
///
///   GetCurrentUser(this.repository);
///
///   @override
///   Future<Result<User, AppException>> call() {
///     return repository.getCurrentUser();
///   }
/// }
/// ```
abstract class NoParamsUseCase<T> {
  /// Executes the use case without parameters.
  ///
  /// Returns a [Result] containing either the success value of type [T]
  /// or an [AppException] on failure.
  Future<Result<T, AppException>> call();
}
