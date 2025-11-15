import 'package:taletime/core/use_cases/use_case.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';

class GetColorSuggestionsParams {
  const GetColorSuggestionsParams();
}

class GetColorSuggestions extends UseCase<List<String>, GetColorSuggestionsParams> {
  const GetColorSuggestions(this._repository);

  final CharacterRepository _repository;

  @override
  Future<Result<List<String>, AppException>> call(GetColorSuggestionsParams params) async {
    return _repository.getColorSuggestions();
  }
}