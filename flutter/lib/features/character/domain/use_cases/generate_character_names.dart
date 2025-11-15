import 'package:taletime/core/use_cases/use_case.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';

class GenerateCharacterNamesParams {
  const GenerateCharacterNamesParams({
    required this.type,
    required this.traits,
  });

  final CharacterType type;
  final List<String> traits;
}

class GenerateCharacterNames extends UseCase<List<String>, GenerateCharacterNamesParams> {
  const GenerateCharacterNames(this._repository);

  final CharacterRepository _repository;

  @override
  Future<Result<List<String>, AppException>> call(GenerateCharacterNamesParams params) async {
    return _repository.generateCharacterNames(
      type: params.type,
      traits: params.traits,
    );
  }
}