import '../dummy/dummy_data.dart';
import '../models/app_notification.dart';

abstract interface class NotificationRepository {
  Future<List<AppNotification>> getNotifications();
}

class DummyNotificationRepository implements NotificationRepository {
  const DummyNotificationRepository();

  @override
  Future<List<AppNotification>> getNotifications() async =>
      List.unmodifiable(DummyData.notifications);
}
