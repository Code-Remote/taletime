import 'package:equatable/equatable.dart';
import 'package:taletime/features/authentication/domain/entities/authentication_status.dart';

class AuthenticationWrapperState extends Equatable {
  const AuthenticationWrapperState({this.status = AuthenticationStatus.unauthenticated, this.error});

  final AuthenticationStatus status;

  bool get isGuest => status == AuthenticationStatus.unauthenticated;
  final String? error;

  AuthenticationWrapperState copyWith({AuthenticationStatus? status, String? error}) {
    return AuthenticationWrapperState(status: status ?? this.status, error: error ?? this.error);
  }

  @override
  List<Object?> get props => [status, isGuest, error];
}
