import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/services/local_storage_service.dart';

abstract class SettingsLocalDataSource {}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  SettingsLocalDataSourceImpl({required LocalStorageService localStorageService})
    : _localStorageService = localStorageService;

  final LocalStorageService _localStorageService;
}
