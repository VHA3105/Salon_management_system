import 'package:flutter/material.dart';
import '../Notifications/services/notification_service.dart';
import '../Notifications/models/notification_model.dart';

/// Example Usage of Notification System
/// This demonstrates how to use the notification system in your app

class NotificationExamples {
  /// Initialize notifications with mock data
  static void initializeMockNotifications() {
    NotificationService.instance.initializeMockData();
  }

  /// Example: Add notification on check-in
  static void addCheckInNotification(String username, String serviceType) {
    NotificationService.instance.addNotification(
      NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Check-in thành công',
        subtitle: '$username - $serviceType',
        icon: Icons.login,
        color: Colors.green,
        timestamp: DateTime.now(),
        type: NotificationType.checkin,
        metadata: {
          'username': username,
          'serviceType': serviceType,
        },
      ),
    );
  }

  /// Example: Add notification on new booking
  static void addBookingNotification({
    required String customername,
    required String serviceName,
    required DateTime appointmentTime,
  }) {
    NotificationService.instance.addNotification(
      NotificationModel(
        id: 'booking_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Lịch hẹn mới',
        subtitle: '$customername - $serviceName',
        icon: Icons.calendar_today,
        color: Colors.blue,
        timestamp: DateTime.now(),
        type: NotificationType.booking,
        metadata: {
          'customerName': customername,
          'serviceName': serviceName,
          'appointmentTime': appointmentTime.toIso8601String(),
        },
      ),
    );
  }

  /// Example: Add notification on payment completion
  static void addPaymentNotification({
    required String customerName,
    required double amount,
    required String currency,
  }) {
    NotificationService.instance.addNotification(
      NotificationModel(
        id: 'payment_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Thanh toán hoàn tất',
        subtitle: '$customerName - ${amount.toStringAsFixed(0)} $currency',
        icon: Icons.payment,
        color: Colors.orange,
        timestamp: DateTime.now(),
        type: NotificationType.payment,
        metadata: {
          'customerName': customerName,
          'amount': amount,
          'currency': currency,
        },
      ),
    );
  }

  /// Example: Add notification for service completion
  static void addServiceCompletionNotification({
    required String serviceName,
    required String staff,
    required String customer,
  }) {
    NotificationService.instance.addNotification(
      NotificationModel(
        id: 'service_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Dịch vụ hoàn thành',
        subtitle: '$customer - $serviceName bởi $staff',
        icon: Icons.check_circle,
        color: Colors.green,
        timestamp: DateTime.now(),
        type: NotificationType.service,
        metadata: {
          'serviceName': serviceName,
          'staff': staff,
          'customer': customer,
        },
      ),
    );
  }

  /// Example: Add system notification
  static void addSystemNotification({
    required String title,
    required String message,
  }) {
    NotificationService.instance.addNotification(
      NotificationModel(
        id: 'system_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        subtitle: message,
        icon: Icons.info_outlined,
        color: Colors.blue,
        timestamp: DateTime.now(),
        type: NotificationType.system,
      ),
    );
  }

  /// Example: Add alert notification
  static void addAlertNotification({
    required String title,
    required String message,
  }) {
    NotificationService.instance.addNotification(
      NotificationModel(
        id: 'alert_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        subtitle: message,
        icon: Icons.warning_outlined,
        color: Colors.red,
        timestamp: DateTime.now(),
        type: NotificationType.alert,
      ),
    );
  }

  /// Example: Get unread count
  static int getUnreadCount() {
    return NotificationService.instance.unreadCount;
  }

  /// Example: Mark notification as read
  static void markAsRead(String notificationId) {
    NotificationService.instance.markAsRead(notificationId);
  }

  /// Example: Mark all as read
  static void markAllAsRead() {
    NotificationService.instance.markAllAsRead();
  }

  /// Example: Get all notifications
  static List<NotificationModel> getAllNotifications() {
    return NotificationService.instance.notifications;
  }

  /// Example: Get unread notifications
  static List<NotificationModel> getUnreadNotifications() {
    return NotificationService.instance.getUnreadNotifications();
  }

  /// Example: Get notifications by type
  static List<NotificationModel> getNotificationsByType(
    NotificationType type,
  ) {
    return NotificationService.instance.getNotificationsByType(type);
  }

  /// Example: Delete notification
  static void deleteNotification(String notificationId) {
    NotificationService.instance.deleteNotification(notificationId);
  }

  /// Example: Clear all notifications
  static void clearAllNotifications() {
    NotificationService.instance.clearAllNotifications();
  }
}

/// Example Widget: Using notifications in UI
class NotificationExampleWidget extends StatefulWidget {
  const NotificationExampleWidget({Key? key}) : super(key: key);

  @override
  State<NotificationExampleWidget> createState() =>
      _NotificationExampleWidgetState();
}

class _NotificationExampleWidgetState extends State<NotificationExampleWidget> {
  late final NotificationService _notificationService;

  @override
  void initState() {
    super.initState();
    _notificationService = NotificationService.instance;
    // Initialize with some test data
    _notificationService.initializeMockData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Examples'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Show unread count
          ValueListenableBuilder<int>(
            valueListenable: _notificationService.unreadCountNotifier,
            builder: (context, unreadCount, _) {
              return Text(
                'Unread: $unreadCount',
                style: Theme.of(context).textTheme.headlineSmall,
              );
            },
          ),
          const SizedBox(height: 16),

          // List notifications
          ValueListenableBuilder<List<NotificationModel>>(
            valueListenable: _notificationService.notificationStream,
            builder: (context, notifications, _) {
              if (notifications.isEmpty) {
                return const Center(
                  child: Text('No notifications'),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: notifications.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return ListTile(
                    leading: Icon(
                      notification.icon,
                      color: notification.color,
                    ),
                    title: Text(notification.title),
                    subtitle: Text(notification.subtitle),
                    trailing: Text(notification.formattedTime),
                    onTap: () {
                      if (!notification.isRead) {
                        _notificationService.markAsRead(notification.id);
                      }
                    },
                  );
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // Action buttons
          ElevatedButton(
            onPressed: () {
              NotificationExamples.addCheckInNotification(
                'Nguyễn Văn A',
                'Haircut Service',
              );
            },
            child: const Text('Add Check-in Notification'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              NotificationExamples.addBookingNotification(
                customername: 'Trần Thị B',
                serviceName: 'Spa Treatment',
                appointmentTime: DateTime.now().add(const Duration(hours: 2)),
              );
            },
            child: const Text('Add Booking Notification'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              NotificationExamples.addPaymentNotification(
                customerName: 'Lê Văn C',
                amount: 2500000,
                currency: 'VND',
              );
            },
            child: const Text('Add Payment Notification'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              _notificationService.markAllAsRead();
            },
            child: const Text('Mark All as Read'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              _notificationService.clearAllNotifications();
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}
