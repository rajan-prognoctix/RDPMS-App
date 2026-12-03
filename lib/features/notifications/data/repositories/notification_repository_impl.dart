import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/new_alerts.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource remote;
  NotificationRepositoryImpl({required this.remote});

  /// Read state is kept on the phone for this session: the API has no
  /// "mark as read" call.
  final _readIds = <String>{};
  List<String> _lastIds = const [];

  /// Notifications made from F02 new alerts this session.
  final _newAlertIds = <String>{};

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() => apiCall(() async {
        final items = await remote.getNotifications();
        _lastIds = items.map((n) => n.id).toList();
        return [
          for (final n in items) n.toNotification(read: _readIds.contains(n.id)),
        ]..sort((a, b) => b.time.compareTo(a.time));
      });

  @override
  Future<Either<Failure, NewAlerts>> getNewAlerts(DateTime since) => apiCall(() async {
        final reply = await remote.getNewAlerts(since: since);
        final items = reply.toNotifications(isRead: _readIds.contains)
          ..sort((a, b) => b.time.compareTo(a.time));
        _newAlertIds.addAll(items.map((n) => n.id));
        return NewAlerts(items: items, serverTime: reply.serverTime);
      });

  @override
  Future<Either<Failure, Unit>> markRead(String id) async {
    _readIds.add(id);
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> markAllRead() async {
    _readIds
      ..addAll(_lastIds)
      ..addAll(_newAlertIds);
    return right(unit);
  }
}
