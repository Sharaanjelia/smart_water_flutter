import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repo = NotificationRepository();

  List<NotificationModel> get notifications => _repo.notifications;
  int get unreadCount => _repo.unreadCount;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void init() {
    refreshNotifications();
  }

  /// Mengambil notifikasi terbaru dari server Laravel API
  Future<void> refreshNotifications() async {
    _isLoading = true;
    notifyListeners();
    await _repo.fetchNotifications();
    _isLoading = false;
    notifyListeners();
  }

  /// Menandai satu notifikasi sebagai telah dibaca
  Future<void> markAsRead(dynamic id) async {
    await _repo.markAsRead(id);
    notifyListeners();
  }

  /// Menandai seluruh notifikasi sebagai telah dibaca
  Future<void> markAllAsRead() async {
    await _repo.markAllAsRead();
    notifyListeners();
  }
}
