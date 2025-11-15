import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/notifications/domain/entities/notifications.dart';

/// Repository interface for Notifications
///
/// Defines the contract between presentation and data layers.
abstract class NotificationsRepository {
  /// Fetches a Notifications entity
  ///
  /// Returns a [Result] containing either:
  /// - Success: A [Notifications] entity
  /// - Failure: An [AppException] (e.g., NotificationsExceptionNotFound)
  Future<Result<Notifications, AppException>> getNotifications();

  // TODO: Add your additional repository methods here
}
