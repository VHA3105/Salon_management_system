import 'package:flutter/material.dart';
import '../models/notification_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  static NotificationService get instance => _instance;

  final List<NotificationModel> _notifications = [];
  final ValueNotifier<List<NotificationModel>> _notificationNotifier =
      ValueNotifier<List<NotificationModel>>([]);

  ValueNotifier<List<NotificationModel>> get notificationStream =>
      _notificationNotifier;

  List<NotificationModel> get notifications => _notifications;

  int get unreadCount => _notifications.where((notif) => !notif.isRead).length;

  ValueNotifier<int> unreadCountNotifier = ValueNotifier<int>(0);

  /// Add a new notification
  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    _notificationNotifier.value = List.from(_notifications);
    _updateUnreadCount();
  }

  /// Add multiple notifications
  void addNotifications(List<NotificationModel> notifications) {
    _notifications.insertAll(0, notifications);
    _notificationNotifier.value = List.from(_notifications);
    _updateUnreadCount();
  }

  /// Mark notification as read
  void markAsRead(String notificationId) {
    final index =
        _notifications.indexWhere((notif) => notif.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _notificationNotifier.value = List.from(_notifications);
      _updateUnreadCount();
    }
  }

  /// Mark all notifications as read
  void markAllAsRead() {
    _notifications.replaceRange(
      0,
      _notifications.length,
      _notifications.map((notif) => notif.copyWith(isRead: true)).toList(),
    );
    _notificationNotifier.value = List.from(_notifications);
    _updateUnreadCount();
  }

  /// Delete notification
  void deleteNotification(String notificationId) {
    _notifications.removeWhere((notif) => notif.id == notificationId);
    _notificationNotifier.value = List.from(_notifications);
    _updateUnreadCount();
  }

  /// Clear all notifications
  void clearAllNotifications() {
    _notifications.clear();
    _notificationNotifier.value = [];
    _updateUnreadCount();
  }

  /// Get notifications by type
  List<NotificationModel> getNotificationsByType(NotificationType type) {
    return _notifications.where((notif) => notif.type == type).toList();
  }

  /// Get unread notifications
  List<NotificationModel> getUnreadNotifications() {
    return _notifications.where((notif) => !notif.isRead).toList();
  }

  /// Update unread count
  void _updateUnreadCount() {
    unreadCountNotifier.value = unreadCount;
  }

  /// Initialize with mock data (for testing)
  void initializeMockData() {
    final now = DateTime.now();
    addNotifications([
      NotificationModel(
        id: '1',
        title: 'Check-in thành công',
        subtitle: 'Nguyễn Văn A - Haircut Service',
        icon: Icons.login,
        color: Colors.green,
        timestamp: now.subtract(const Duration(hours: 1)),
        type: NotificationType.checkin,
        isRead: false,
        metadata: {'userId': 'user1', 'service': 'Haircut Service'},
      ),
      NotificationModel(
        id: '2',
        title: 'Lịch hẹn mới',
        subtitle: 'Trần Thị B - Spa Treatment',
        icon: Icons.calendar_today,
        color: Colors.blue,
        timestamp: now.subtract(const Duration(hours: 2)),
        type: NotificationType.booking,
        isRead: false,
        metadata: {'userId': 'user2', 'service': 'Spa Treatment'},
      ),
      NotificationModel(
        id: '3',
        title: 'Thanh toán hoàn tất',
        subtitle: 'Lê Văn C - 2,500,000 VND',
        icon: Icons.payment,
        color: Colors.orange,
        timestamp: now.subtract(const Duration(hours: 3)),
        type: NotificationType.payment,
        isRead: true,
        metadata: {'amount': '2500000', 'currency': 'VND'},
      ),
    ]);
  }
}
