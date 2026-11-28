import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';

class NotificationApiService {
  static final NotificationApiService _instance =
      NotificationApiService._internal();
  factory NotificationApiService() => _instance;
  NotificationApiService._internal();

  final ApiClient _client = ApiClient();

  /// Mengambil daftar notifikasi pengguna aktif (GET /api/v1/notifications)
  Future<Map<String, dynamic>> fetchNotifications() async {
    final response = await _client.get(
      ApiConfig.notifications,
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      final notifs = (response['notifications'] as List<dynamic>?)
              ?.map((item) => item as Map<String, dynamic>)
              .toList() ??
          <Map<String, dynamic>>[];
      final unreadCount = response['unreadCount'] is int
          ? response['unreadCount'] as int
          : int.tryParse(response['unreadCount']?.toString() ?? '0') ?? 0;

      return {
        'notifications': notifs,
        'unreadCount': unreadCount,
      };
    }
    return {'notifications': <Map<String, dynamic>>[], 'unreadCount': 0};
  }

  /// Menandai satu notifikasi sebagai telah dibaca (POST /api/v1/notifications/{id}/read)
  Future<bool> markAsRead(dynamic id) async {
    try {
      final response = await _client.post(
        '${ApiConfig.notifications}/$id/read',
        requiresAuth: true,
      );
      if (response is Map<String, dynamic>) {
        return response['ok'] == true;
      }
    } catch (_) {}
    return false;
  }

  /// Menandai seluruh notifikasi sebagai telah dibaca (POST /api/v1/notifications/mark-all-read)
  Future<bool> markAllAsRead() async {
    try {
      final response = await _client.post(
        ApiConfig.notificationMarkAllRead,
        requiresAuth: true,
      );
      if (response is Map<String, dynamic>) {
        return response['ok'] == true;
      }
    } catch (_) {}
    return false;
  }
}
