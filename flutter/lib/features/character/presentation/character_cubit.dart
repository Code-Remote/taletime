import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';

part 'character_state.dart';
part 'character_event.dart';

/// Cubit for Character screen
///
/// Extends Cubit<CharacterState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class CharacterCubit extends Cubit<CharacterState>
    with BlocPresentationMixin<CharacterState, CharacterEvent> {
  CharacterCubit({
    required CharacterRepository repository,
  })  : _repository = repository,
        super(const CharacterState());

  final CharacterRepository _repository;

  /// Demo method showing the pattern for loading data
  Future<void> handleCharacterTap() async {
    safeEmit(state.copyWith(isLoading: true));

    // TODO: Replace with your actual repository method
    final result = await _repository.getCurrentCharacter();

    if (result.isSuccess) {
      final character = result.data!;
      safeEmit(state.copyWith(
        isLoading: false,
        character: character,
      ));
    } else {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(CharacterErrorEvent(result.exception));
    }
  }

  // TODO: Add your additional cubit methods here
}
