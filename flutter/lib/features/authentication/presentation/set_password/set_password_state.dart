import 'package:equatable/equatable.dart';
import 'package:taletime/core/exceptions/app_exception.dart';

class SetPasswordState extends Equatable {
  const SetPasswordState({
    required this.email,
    required this.name,
    required this.isResetPassword,
    required this.token,
    this.isSubmitting = false,
    this.exception,
  });

  final String email;
  final String token;
  final String? name;
  final bool isResetPassword;
  final bool isSubmitting;
  final AppException? exception;

  SetPasswordState copyWith({
    bool? isSubmitting,
    AppException? exception,
    bool clearException = false,
  }) {
    return SetPasswordState(
      email: email,
      name: name,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isResetPassword: isResetPassword,
      token: token,
      exception: clearException ? null : (exception ?? this.exception),
    );
  }

  @override
  List<Object?> get props => [email, name, isResetPassword, isSubmitting, token, exception];
}
