import 'dart:convert';
import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/data/models/character_model.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/domain/exceptions/character_exceptions.dart';

/// Local data source for Character
///
/// Handles local storage operations using LocalStorageService.
class CharacterLocalDataSource {
  CharacterLocalDataSource({
    required LocalStorageService localStorageService,
  }) : _localStorageService = localStorageService;

  final LocalStorageService _localStorageService;

  static const String _charactersKey = 'characters';
  static const String _currentCharacterKey = 'current_character';

  Future<Result<CharacterModel, AppException>> getCharacterById(String id) async {
    try {
      final result = await _localStorageService.read(_charactersKey);
      if (result.isFailure) {
        return Result.failure(CharacterExceptionNotFound());
      }

      final charactersJson = result.data;
      final charactersList = jsonDecode(charactersJson) as List<dynamic>;
      final characterMap = charactersList.firstWhere(
        (c) => c['id'] == id,
        orElse: () => null,
      );

      if (characterMap == null) {
        return Result.failure(CharacterExceptionNotFound());
      }

      return Result.success(CharacterModel.fromJson(characterMap as Map<String, dynamic>));
    } catch (e) {
      return Result.failure(CharacterExceptionDataLoadFailed());
    }
  }

  Future<Result<List<CharacterModel>, AppException>> getAllCharacters() async {
    try {
      final result = await _localStorageService.read(_charactersKey);
      if (result.isFailure) {
        return Result.success([]);
      }

      final charactersJson = result.data;
      final charactersList = jsonDecode(charactersJson) as List<dynamic>;
      final characters = charactersList
          .map((c) => CharacterModel.fromJson(c as Map<String, dynamic>))
          .toList();

      return Result.success(characters);
    } catch (e) {
      return Result.failure(CharacterExceptionDataLoadFailed());
    }
  }

  Future<Result<CharacterModel, AppException>> saveCharacter(CharacterEntity character) async {
    try {
      // Get existing characters
      final result = await _localStorageService.read(_charactersKey);
      final List<dynamic> charactersList = result.isSuccess
          ? jsonDecode(result.data) as List<dynamic>
          : [];

      // Convert entity to model
      final model = CharacterModel.fromEntity(character);

      // Add or update character
      final existingIndex = charactersList.indexWhere((c) => c['id'] == character.id);
      if (existingIndex != -1) {
        charactersList[existingIndex] = model.toJson();
      } else {
        charactersList.add(model.toJson());
      }

      // Save updated list
      await _localStorageService.write(_charactersKey, jsonEncode(charactersList));

      return Result.success(model);
    } catch (e) {
      return Result.failure(CharacterExceptionSaveFailed());
    }
  }

  Future<Result<void, AppException>> deleteCharacter(String id) async {
    try {
      // Get existing characters
      final result = await _localStorageService.read(_charactersKey);
      if (result.isFailure) {
        return Result.failure(CharacterExceptionNotFound());
      }

      final charactersJson = result.data;
      final charactersList = jsonDecode(charactersJson) as List<dynamic>;

      // Remove character
      charactersList.removeWhere((c) => c['id'] == id);

      await _localStorageService.write(_charactersKey, jsonEncode(charactersList));

      // Check if deleted character was current character
      final currentResult = await _localStorageService.read(_currentCharacterKey);
      if (currentResult.isSuccess) {
        final currentCharacter = jsonDecode(currentResult.data) as Map<String, dynamic>;
        if (currentCharacter['id'] == id) {
          await _localStorageService.delete(_currentCharacterKey);
        }
      }

      return Result.success(null);
    } catch (e) {
      return Result.failure(CharacterExceptionDeleteFailed());
    }
  }

  Future<Result<void, AppException>> setCurrentCharacter(CharacterEntity character) async {
    try {
      final model = CharacterModel.fromEntity(character);
      await _localStorageService.write(_currentCharacterKey, jsonEncode(model.toJson()));
      return Result.success(null);
    } catch (e) {
      return Result.failure(CharacterExceptionSaveFailed());
    }
  }

  Future<Result<CharacterModel, AppException>> getCurrentCharacter() async {
    try {
      final result = await _localStorageService.read(_currentCharacterKey);
      if (result.isFailure) {
        return Result.failure(CharacterExceptionNotFound());
      }

      final characterJson = result.data;
      final characterMap = jsonDecode(characterJson) as Map<String, dynamic>;
      return Result.success(CharacterModel.fromJson(characterMap));
    } catch (e) {
      return Result.failure(CharacterExceptionDataLoadFailed());
    }
  }
}
