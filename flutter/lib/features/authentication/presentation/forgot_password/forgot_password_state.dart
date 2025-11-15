import 'package:equatable/equatable.dart';
import 'package:taletime/core/exceptions/app_exception.dart';

/// Represents the different states of the forgot password process.
///
/// This sealed class ensures that all possible forgot password states are explicitly
/// handled in the UI layer, providing compile-time guarantees about state management.
///
/// The states follow a typical async operation pattern:
/// - Initial: Starting state
/// - Loading: Operation in progress
/// - Success: Operation completed successfully
/// - Error: Operation failed with an error message
class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({required this.isLoading});

  final bool isLoading;

  @override
  List<Object?> get props => [isLoading];
}
