import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';

/// Repository interface for Character
///
/// Defines the contract between presentation and data layers.
abstract class CharacterRepository {
  /// Fetches a Character entity by ID
  ///
  /// Returns a [Result] containing either:
  /// - Success: A [CharacterEntity]
  /// - Failure: An [AppException] (e.g., CharacterExceptionNotFound)
  Future<Result<CharacterEntity, AppException>> getCharacterById(String id);

  /// Fetches all saved characters
  ///
  /// Returns a [Result] containing either:
  /// - Success: A list of [CharacterEntity] objects
  /// - Failure: An [AppException]
  Future<Result<List<CharacterEntity>, AppException>> getAllCharacters();

  /// Saves a character locally
  ///
  /// Returns a [Result] containing either:
  /// - Success: The saved [CharacterEntity]
  /// - Failure: An [AppException]
  Future<Result<CharacterEntity, AppException>> saveCharacter(CharacterEntity character);

  /// Deletes a character by ID
  ///
  /// Returns a [Result] containing either:
  /// - Success: void
  /// - Failure: An [AppException]
  Future<Result<void, AppException>> deleteCharacter(String id);

  /// Sets the current active character for story creation
  ///
  /// Returns a [Result] containing either:
  /// - Success: void
  /// - Failure: An [AppException]
  Future<Result<void, AppException>> setCurrentCharacter(CharacterEntity character);

  /// Gets the current active character
  ///
  /// Returns a [Result] containing either:
  /// - Success: A [CharacterEntity]
  /// - Failure: An [AppException] (e.g., CharacterExceptionNotFound)
  Future<Result<CharacterEntity, AppException>> getCurrentCharacter();

  /// Generates character name suggestions based on type and traits
  ///
  /// Returns a [Result] containing either:
  /// - Success: A list of name suggestions
  /// - Failure: An [AppException]
  Future<Result<List<String>, AppException>> generateCharacterNames({
    required CharacterType type,
    required List<String> traits,
  });

  /// Generates a character image using AI
  ///
  /// Returns a [Result] containing either:
  /// - Success: The image URL
  /// - Failure: An [AppException]
  Future<Result<String, AppException>> generateCharacterImage({
    required CharacterEntity character,
    required bool isReference,
  });

  /// Gets character trait suggestions based on type
  ///
  /// Returns a [Result] containing either:
  /// - Success: A list of trait suggestions
  /// - Failure: An [AppException]
  Future<Result<List<String>, AppException>> getTraitSuggestions(CharacterType type);

  /// Gets color suggestions for character generation
  ///
  /// Returns a [Result] containing either:
  /// - Success: A list of color suggestions
  /// - Failure: An [AppException]
  Future<Result<List<String>, AppException>> getColorSuggestions();
}
