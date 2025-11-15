/// A functional programming construct for handling operations that can fail.
///
/// `Result<T, E>` represents the outcome of an operation that can either succeed
/// with a value of type T or fail with an exception of type E. This pattern,
/// also known as Either or Result type, enables explicit error handling without
/// using exceptions for control flow.
///
/// Key benefits:
/// - **Explicit error handling**: Forces consideration of both success and failure
/// - **Type safety**: Compile-time guarantees about error handling
/// - **Composability**: Can be chained and transformed functionally
/// - **No hidden exceptions**: All failure modes are visible in the type signature
///
/// Type parameters:
/// - `T`: The type of the success value
/// - `E`: The type of the exception (must extend Exception)
///
/// Usage patterns:
/// ```dart
/// // Returning a Result
/// Future<Result<User, AppException>> getUser(String id) async {
///   try {
///     final user = await api.fetchUser(id);
///     return Result.success(user);
///   } on NetworkException catch (e) {
///     return Result.failure(e);
///   }
/// }
///
/// // Handling a Result
/// final result = await getUser('123');
/// result.when(
///   success: (user) => showUser(user),
///   failure: (exception) => showError(exception.message),
/// );
///
/// // Pattern matching
/// switch (result) {
///   case Success(:final data):
///     print('User: ${data.name}');
///   case Failure(:final exception):
///     print('Error: $exception');
/// }
///
/// // Direct access (use with caution)
/// if (result.isSuccess) {
///   processUser(result.data);
/// }
/// ```
///
/// Design notes:
/// - Immutable by design with final fields
/// - Supports pattern matching with sealed classes
/// - Getter methods provide direct access when needed
/// - Encourages functional error handling patterns
///
/// This type is central to the application's error handling strategy,
/// replacing traditional try-catch blocks with explicit, type-safe
/// error propagation.
sealed class Result<T, E extends Exception> {
  const Result._();

  const factory Result.success(T data) = Success<T, E>;
  const factory Result.failure(E exception) = Failure<T, E>;

  /// Returns true if this is a Success result
  bool get isSuccess => this is Success<T, E>;

  /// Returns true if this is a Failure result
  bool get isFailure => this is Failure<T, E>;

  /// Gets the success data. Throws if this is a Failure.
  T get data {
    if (this is Success<T, E>) {
      return (this as Success<T, E>).data;
    }
    throw StateError('Cannot get data from a Failure result');
  }

  /// Gets the exception. Throws if this is a Success.
  E get exception {
    if (this is Failure<T, E>) {
      return (this as Failure<T, E>).exception;
    }
    throw StateError('Cannot get exception from a Success result');
  }

  /// Pattern matching method for handling both success and failure cases
  R when<R>({required R Function(T data) success, required R Function(E exception) failure}) {
    if (this is Success<T, E>) {
      return success((this as Success<T, E>).data);
    } else {
      return failure((this as Failure<T, E>).exception);
    }
  }

  /// Maps the success value to a new value while preserving failures
  Result<R, E> map<R>(R Function(T data) transform) {
    if (this is Success<T, E>) {
      return Result.success(transform((this as Success<T, E>).data));
    } else {
      return Result.failure((this as Failure<T, E>).exception);
    }
  }

  /// Maps the failure to a new exception while preserving success
  Result<T, F> mapError<F extends Exception>(F Function(E exception) transform) {
    if (this is Failure<T, E>) {
      return Result.failure(transform((this as Failure<T, E>).exception));
    } else {
      return Result.success((this as Success<T, E>).data);
    }
  }

  /// Flat maps the success value, allowing chaining of Result-returning operations
  Result<R, E> flatMap<R>(Result<R, E> Function(T data) transform) {
    if (this is Success<T, E>) {
      return transform((this as Success<T, E>).data);
    } else {
      return Result.failure((this as Failure<T, E>).exception);
    }
  }
}

/// Success case containing the successful result data
final class Success<T, E extends Exception> extends Result<T, E> {
  const Success(this.data) : super._();
  @override
  final T data;

  @override
  bool operator ==(Object other) {
    return identical(this, other) || other is Success<T, E> && runtimeType == other.runtimeType && data == other.data;
  }

  @override
  int get hashCode => Object.hash(runtimeType, data);

  @override
  String toString() => 'Result.success($data)';
}

/// Failure case containing the exception
final class Failure<T, E extends Exception> extends Result<T, E> {
  const Failure(this.exception) : super._();
  @override
  final E exception;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Failure<T, E> && runtimeType == other.runtimeType && exception == other.exception;
  }

  @override
  int get hashCode => Object.hash(runtimeType, exception);

  @override
  String toString() => 'Result.failure($exception)';
}
