import 'package:equatable/equatable.dart';

class StoryEntity extends Equatable {
  const StoryEntity({
    required this.id,
  });

  final String id;


  @override
  List<Object?> get props => [
    id,
  ];
}
