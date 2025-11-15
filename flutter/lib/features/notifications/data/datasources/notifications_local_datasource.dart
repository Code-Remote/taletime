import 'package:taletime/core/services/local_storage_service.dart';

/// Local data source for Notifications
///
/// Handles local storage operations using LocalStorageService.
class NotificationsLocalDataSource {
  NotificationsLocalDataSource({
    required LocalStorageService localStorageService,
  }) : _localStorageService = localStorageService;

  final LocalStorageService _localStorageService;

  // TODO: Add your local storage methods here
}
