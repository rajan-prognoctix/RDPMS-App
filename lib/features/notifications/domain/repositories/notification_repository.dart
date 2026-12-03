import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/app_notification.dart';
import '../entities/new_alerts.dart';

abstract class NotificationRepository {
  /// All notifications for the signed-in user, newest first.
  Future<Either<Failure, List<AppNotification>>> getNotifications();

  /// F02 — alerts raised after [since], as "new alert" notifications.
  Future<Either<Failure, NewAlerts>> getNewAlerts(DateTime since);

  Future<Either<Failure, Unit>> markRead(String id);

  Future<Either<Failure, Unit>> markAllRead();
}
