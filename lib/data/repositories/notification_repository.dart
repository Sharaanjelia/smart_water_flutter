import '../models/notification_model.dart';
import '../services/notification_api_service.dart';

class NotificationRepository {
  static final NotificationRepository _instance =
      NotificationRepository._internal();
  factory NotificationRepository() => _instance;
  NotificationRepository._internal();

  final NotificationApiService _apiService = NotificationApiService();

  List<NotificationModel> _notifications = [];
  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  /// Sinkronisasi notifikasi langsung dari Laravel API (GET /api/v1/notifications)
  Future<List<NotificationModel>> fetchNotifications() async {
    try {
      final result = await _apiService.fetchNotifications();
      final list = (result['notifications'] as List<Map<String, dynamic>>)
          .map((item) => NotificationModel.fromMap(item))
          .toList();

      _notifications = list;
      _unreadCount = result['unreadCount'] as int? ??
          list.where((n) => !n.isRead).length;
      return _notifications;
    } catch (_) {
      return _notifications;
    }
  }

  /// Menandai satu notifikasi sebagai telah dibaca
  Future<bool> markAsRead(dynamic id) async {
    final idx =
        _notifications.indexWhere((n) => n.id.toString() == id.toString());
    if (idx != -1 && !_notifications[idx].isRead) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      if (_unreadCount > 0) _unreadCount--;
    }

    try {
      final intId = int.tryParse(id.toString());
      if (intId != null) {
        return await _apiService.markAsRead(intId);
      }
    } catch (_) {}
    return true;
  }

  /// Menandai seluruh notifikasi sebagai telah dibaca
  Future<bool> markAllAsRead() async {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    _unreadCount = 0;

    try {
      return await _apiService.markAllAsRead();
    } catch (_) {
      return true;
    }
  }
}
