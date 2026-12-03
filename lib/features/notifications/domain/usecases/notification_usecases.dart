import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification.dart';
import '../entities/new_alerts.dart';
import '../repositories/notification_repository.dart';

class GetNotifications implements UseCase<List<AppNotification>, NoParams> {
  final NotificationRepository repository;
  GetNotifications(this.repository);

  @override
  Future<Either<Failure, List<AppNotification>>> call(NoParams params) =>
      repository.getNotifications();
}

/// [String] = notification id.
class MarkNotificationRead implements UseCase<Unit, String> {
  final NotificationRepository repository;
  MarkNotificationRead(this.repository);

  @override
  Future<Either<Failure, Unit>> call(String id) => repository.markRead(id);
}

class MarkAllNotificationsRead implements UseCase<Unit, NoParams> {
  final NotificationRepository repository;
  MarkAllNotificationsRead(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => repository.markAllRead();
}

/// F02 — new alerts since [DateTime] (the last server time received).
class GetNewAlerts implements UseCase<NewAlerts, DateTime> {
  final NotificationRepository repository;
  GetNewAlerts(this.repository);

  @override
  Future<Either<Failure, NewAlerts>> call(DateTime since) => repository.getNewAlerts(since);
}
