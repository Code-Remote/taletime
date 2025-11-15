import 'package:equatable/equatable.dart';

class {{feature_name.pascalCase()}}Entity extends Equatable {
  const {{feature_name.pascalCase()}}Entity({
    required this.id,
  });

  final String id;


  @override
  List<Object?> get props => [
    id,
  ];
}
