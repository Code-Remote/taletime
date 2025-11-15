import 'package:taletime/core/use_cases/use_case.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';

class SaveCharacterParams {
  const SaveCharacterParams({required this.character});
  final CharacterEntity character;
}

class SaveCharacter extends UseCase<CharacterEntity, SaveCharacterParams> {
  const SaveCharacter(this._repository);

  final CharacterRepository _repository;

  @override
  Future<Result<CharacterEntity, AppException>> call(SaveCharacterParams params) async {
    return _repository.saveCharacter(params.character);
  }
}