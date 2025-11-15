import 'package:taletime/features/settings/domain/repositories/settings_repository.dart';
import 'package:taletime/features/settings/data/datasources/settings_remote_datasource.dart';
import 'package:taletime/features/settings/data/datasources/settings_local_datasource.dart';

/// Repository implementation for Settings
///
/// Coordinates between remote and local data sources.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({
    required SettingsRemoteDataSource remoteDataSource,
    required SettingsLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  final SettingsRemoteDataSource _remoteDataSource;
  final SettingsLocalDataSource _localDataSource;

  // TODO: Implement your repository methods here
}
