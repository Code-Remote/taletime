import 'package:equatable/equatable.dart';

class Notifications extends Equatable {
  const Notifications({
    required this.id,
  });

  final String id;

  @override
  List<Object?> get props => [
    id,
  ];
}
