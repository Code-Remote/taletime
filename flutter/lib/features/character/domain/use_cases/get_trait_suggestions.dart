import 'package:taletime/core/use_cases/use_case.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';

class GetTraitSuggestionsParams {
  const GetTraitSuggestionsParams({required this.type});
  final CharacterType type;
}

class GetTraitSuggestions extends UseCase<List<String>, GetTraitSuggestionsParams> {
  const GetTraitSuggestions(this._repository);

  final CharacterRepository _repository;

  @override
  Future<Result<List<String>, AppException>> call(GetTraitSuggestionsParams params) async {
    return _repository.getTraitSuggestions(params.type);
  }
}