import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/character/data/datasources/character_remote_datasource.dart';
import 'package:taletime/features/character/data/datasources/character_local_datasource.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/services/firebase_ai_service.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/domain/exceptions/character_exceptions.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/fallback_content_provider.dart';

/// Repository implementation for Character
///
/// Coordinates between remote and local data sources.
class CharacterRepositoryImpl implements CharacterRepository {
  CharacterRepositoryImpl({
    required CharacterRemoteDataSource remoteDataSource,
    required CharacterLocalDataSource localDataSource,
    required UserRepository userRepository,
    required FirebaseAIService firebaseAIService,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _userRepository = userRepository,
        _firebaseAIService = firebaseAIService;

  final CharacterRemoteDataSource _remoteDataSource;
  final CharacterLocalDataSource _localDataSource;
  final UserRepository _userRepository;
  final FirebaseAIService _firebaseAIService;

  @override
  Future<Result<CharacterEntity, AppException>> getCharacterById(String id) async {
    try {
      final result = await _localDataSource.getCharacterById(id);
      return result.when(
        success: (model) => Result.success(model.toEntity()),
        failure: (exception) => Result.failure(exception),
      );
    } catch (e) {
      return Result.failure(CharacterExceptionNotFound());
    }
  }

  @override
  Future<Result<List<CharacterEntity>, AppException>> getAllCharacters() async {
    try {
      final result = await _localDataSource.getAllCharacters();
      return result.when(
        success: (models) => Result.success(
          models.map((m) => m.toEntity()).toList(),
        ),
        failure: (exception) => Result.failure(exception),
      );
    } catch (e) {
      return Result.failure(CharacterExceptionDataLoadFailed());
    }
  }

  @override
  Future<Result<CharacterEntity, AppException>> saveCharacter(CharacterEntity character) async {
    try {
      final result = await _localDataSource.saveCharacter(character);
      return result.when(
        success: (model) => Result.success(model.toEntity()),
        failure: (exception) => Result.failure(exception),
      );
    } catch (e) {
      return Result.failure(CharacterExceptionSaveFailed());
    }
  }

  @override
  Future<Result<void, AppException>> deleteCharacter(String id) async {
    try {
      final result = await _localDataSource.deleteCharacter(id);
      return result.when(
        success: (_) => Result.success(null),
        failure: (exception) => Result.failure(exception),
      );
    } catch (e) {
      return Result.failure(CharacterExceptionDeleteFailed());
    }
  }

  @override
  Future<Result<void, AppException>> setCurrentCharacter(CharacterEntity character) async {
    try {
      final result = await _localDataSource.setCurrentCharacter(character);
      return result.when(
        success: (_) => Result.success(null),
        failure: (exception) => Result.failure(exception),
      );
    } catch (e) {
      return Result.failure(CharacterExceptionSaveFailed());
    }
  }

  @override
  Future<Result<CharacterEntity, AppException>> getCurrentCharacter() async {
    try {
      final result = await _localDataSource.getCurrentCharacter();
      return result.when(
        success: (model) => Result.success(model.toEntity()),
        failure: (exception) => Result.failure(exception),
      );
    } catch (e) {
      return Result.failure(CharacterExceptionNotFound());
    }
  }

  @override
  Future<Result<List<String>, AppException>> generateCharacterNames({
    required CharacterType type,
    required List<String> traits,
  }) async {
    try {
      // Get user age for age-appropriate content
      final userResult = await _userRepository.getCurrentUser();
      if (userResult.isFailure) {
        return Result.failure(userResult.exception!);
      }

      final ageGroup = userResult.data!.ageGroup ?? AgeGroup.middle;

      // Use Firebase AI to generate character names
      final result = await _firebaseAIService.generateCharacterNames(
        type: type,
        traits: traits,
        ageGroup: ageGroup,
      );

      if (result.isSuccess) {
        return Result.success(result.data!);
      } else {
        // Fall back to fallback names if AI generation fails
        final names = FallbackContentProvider.getCharacterNames(type);
        return Result.success(names);
      }
    } catch (e) {
      // Fall back to fallback names on any error
      final names = FallbackContentProvider.getCharacterNames(type);
      return Result.success(names);
    }
  }

  @override
  Future<Result<String, AppException>> generateCharacterImage({
    required CharacterEntity character,
    required bool isReference,
  }) async {
    try {
      // Try to get user age for age-appropriate content, default to middle if unavailable
      AgeGroup ageGroup = AgeGroup.middle;
      try {
        final userResult = await _userRepository.getCurrentUser();
        if (userResult.isSuccess && userResult.data?.ageGroup != null) {
          ageGroup = userResult.data!.ageGroup!;
        }
      } catch (_) {
        // Use default age group if user fetch fails
      }

      // Try to generate image with Gemini
      final result = await _firebaseAIService.generateCharacterImageWithGemini(
        characterName: character.name,
        characterType: character.type,
        traits: character.traits,
        colors: character.colorPreferences,
        ageGroup: ageGroup,
      );

      if (result.isSuccess) {
        return Result.success(result.data!);
      } else {
        // Return failure - don't use fallback image
        return Result.failure(
          result.exception ?? CharacterExceptionImageGenerationFailed(),
        );
      }
    } catch (e) {
      // Return failure on any error
      return Result.failure(
        CharacterExceptionImageGenerationFailed(message: e.toString()),
      );
    }
  }

  @override
  Future<Result<List<String>, AppException>> getTraitSuggestions(CharacterType type) async {
    try {
      // Return trait suggestions based on character type
      final traits = _getTraitsByType(type);
      return Result.success(traits);
    } catch (e) {
      return Result.failure(CharacterExceptionDataLoadFailed());
    }
  }

  @override
  Future<Result<List<String>, AppException>> getColorSuggestions() async {
    try {
      // Return available color options
      const colors = [
        'Red',
        'Blue',
        'Green',
        'Yellow',
        'Purple',
        'Orange',
        'Pink',
        'Brown',
        'Gray',
      ];
      return Result.success(colors);
    } catch (e) {
      return Result.failure(CharacterExceptionDataLoadFailed());
    }
  }

  List<String> _getTraitsByType(CharacterType type) {
    switch (type) {
      case CharacterType.animal:
        return ['Brave', 'Friendly', 'Playful', 'Clever', 'Fast', 'Strong', 'Kind', 'Curious', 'Loyal'];
      case CharacterType.fantasy:
        return ['Magical', 'Powerful', 'Fire-breathing', 'Flying', 'Ancient', 'Fierce', 'Majestic', 'Legendary', 'Mystical'];
      case CharacterType.mythical:
        return ['Wise', 'Mysterious', 'Magical', 'Powerful', 'Enchanting', 'Ancient', 'Spell-casting', 'Clever', 'Mystical'];
      case CharacterType.medieval:
        return ['Adventurous', 'Brave', 'Cunning', 'Daring', 'Swashbuckling', 'Treasure-hunting', 'Bold', 'Fearless', 'Clever'];
    }
  }
}