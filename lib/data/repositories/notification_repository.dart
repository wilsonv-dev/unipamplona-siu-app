import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationRepository {
  final NotificationService _service;
  NotificationRepository(this._service);

  Future<List<NotificationModel>> getNotifications() async {
    final data = await _service.getNotifications();
    return data.map((e) => NotificationModel.fromJson(e)).toList();
  }

  Future<int> getUnreadCount() => _service.getUnreadCount();
  Future<void> markRead(int id) => _service.markRead(id);
  Future<void> markAllRead() => _service.markAllRead();
}
