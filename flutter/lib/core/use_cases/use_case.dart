import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';

/// Base class for all use cases
///
/// A use case represents a single business logic operation.
/// Type parameters:
/// - [Type] - The return type of the use case
/// - [Params] - The input parameters for the use case
abstract class UseCase<Type, Params> {
  const UseCase();

  /// Executes the use case
  Future<Result<Type, AppException>> call(Params params);
}
