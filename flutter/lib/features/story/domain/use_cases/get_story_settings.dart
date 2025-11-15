import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/usecases/usecase.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

class GetStorySettings implements UseCase<List<StorySetting>, GetStorySettingsParams> {
  final StoryRepository repository;

  GetStorySettings(this.repository);

  @override
  Future<Result<List<StorySetting>, AppException>> call(GetStorySettingsParams params) async {
    final result = await repository.getStorySettings();

    if (result.isSuccess) {
      // Filter settings based on age group
      final filteredSettings = result.data!
          .where((setting) => setting.isAvailableForAge(params.ageGroup))
          .toList();
      return Result.success(filteredSettings);
    }

    return result;
  }
}

class GetStorySettingsParams {
  final AgeGroup ageGroup;

  GetStorySettingsParams({required this.ageGroup});
}