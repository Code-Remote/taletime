import 'package:taletime/core/use_cases/use_case.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';

class GenerateCharacterImageParams {
  const GenerateCharacterImageParams({
    required this.character,
    required this.isReference,
  });

  final CharacterEntity character;
  final bool isReference;
}

class GenerateCharacterImage extends UseCase<String, GenerateCharacterImageParams> {
  const GenerateCharacterImage(this._repository);

  final CharacterRepository _repository;

  @override
  Future<Result<String, AppException>> call(GenerateCharacterImageParams params) async {
    return _repository.generateCharacterImage(
      character: params.character,
      isReference: params.isReference,
    );
  }
}