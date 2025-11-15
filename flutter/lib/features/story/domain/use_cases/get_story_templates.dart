import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/usecases/usecase.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/story/domain/entities/story_template.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

class GetStoryTemplates implements UseCase<List<StoryTemplate>, GetStoryTemplatesParams> {
  final StoryRepository repository;

  GetStoryTemplates(this.repository);

  @override
  Future<Result<List<StoryTemplate>, AppException>> call(GetStoryTemplatesParams params) async {
    final result = await repository.getStoryTemplates();

    if (result.isSuccess) {
      // Filter templates based on age group
      final filteredTemplates = result.data!
          .where((template) => template.isAvailableForAge(params.ageGroup))
          .toList();
      return Result.success(filteredTemplates);
    }

    return result;
  }
}

class GetStoryTemplatesParams {
  final AgeGroup ageGroup;

  GetStoryTemplatesParams({required this.ageGroup});
}