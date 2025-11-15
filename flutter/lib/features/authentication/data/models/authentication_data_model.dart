import 'package:equatable/equatable.dart';

class AuthenticationDataModel extends Equatable {
  const AuthenticationDataModel({required this.token});

  final String token;

  factory AuthenticationDataModel.fromJson(Map<String, dynamic> json) {
    return AuthenticationDataModel(
      token: json['token'] as String,
    );
  }

  @override
  List<Object?> get props => [token];
}
