import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/storage_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService()
    : _storage = const FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));

  final FlutterSecureStorage _storage;

  Future<Result<String, AppException>> read(String key) async {
    try {
      final value = await _storage.read(key: key);
      return Result.success(value!);
    } catch (e) {
      return Result.failure(StorageException('Failed to read key "$key": $e'));
    }
  }

  Future<Result<void, AppException>> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(StorageException('Failed to write key "$key": $e'));
    }
  }

  Future<Result<void, AppException>> delete(String key) async {
    try {
      await _storage.delete(key: key);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(StorageException('Failed to delete key "$key": $e'));
    }
  }

  Future<Result<void, AppException>> deleteAll() async {
    try {
      await _storage.deleteAll();
      return const Result.success(null);
    } catch (e) {
      return Result.failure(StorageException('Failed to delete all keys: $e'));
    }
  }

  Future<Result<void, AppException>> initializeFirstRun() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool('first_run') ?? true) {
        await _storage.deleteAll();
        await prefs.setBool('first_run', false);
      }
      return const Result.success(null);
    } catch (e) {
      return Result.failure(StorageException('Failed to initialize first run: $e'));
    }
  }
}
