import 'package:equatable/equatable.dart';

class StoryEvent extends Equatable {
  const StoryEvent({
    required this.id,
    required this.description,
    required this.choices,
    this.selectedChoice,
  });

  final String id;
  final String description;
  final List<StoryChoice> choices;
  final int? selectedChoice;

  StoryEvent copyWith({
    String? id,
    String? description,
    List<StoryChoice>? choices,
    int? selectedChoice,
  }) {
    return StoryEvent(
      id: id ?? this.id,
      description: description ?? this.description,
      choices: choices ?? this.choices,
      selectedChoice: selectedChoice ?? this.selectedChoice,
    );
  }

  @override
  List<Object?> get props => [
        id,
        description,
        choices,
        selectedChoice,
      ];
}

class StoryChoice extends Equatable {
  const StoryChoice({
    required this.id,
    required this.text,
    required this.icon,
    this.description,
  });

  final String id;
  final String text;
  final String icon;
  final String? description;

  @override
  List<Object?> get props => [
        id,
        text,
        icon,
        description,
      ];
}