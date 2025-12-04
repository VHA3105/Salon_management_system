/// Setup Guide for Notification System Integration
///
/// Follow these steps to fully integrate the notification system into your app:

// Step 1: Add route in your main navigation file (typically main.dart or app.dart)
//
// import 'screens/Notifications/notifications_screen.dart';
//
// In your route/navigation setup:
//   {
//     'name': '/notifications',
//     'builder': (context) => const NotificationsScreen(),
//   }
//
// Or if using Navigator.pushNamed:
//   Navigator.pushNamed(context, '/notifications');
//
// Or if using direct navigation:
//   Navigator.push(
//     context,
//     MaterialPageRoute(builder: (context) => const NotificationsScreen()),
//   );

// Step 2: Initialize notifications in your main app or at app start
//
// import 'screens/Notifications/services/notification_service.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Initialize notification service with mock data (for development)
//   NotificationService.instance.initializeMockData();
//
//   runApp(const MyApp());
// }

// Step 3: Use NotificationService in your action handlers
//
// Example in check-in handler:
//
// import 'screens/Notifications/index.dart';
//
// Future<void> handleCheckIn(String userId, String service) async {
//   try {
//     // Perform check-in logic
//     await checkInUser(userId, service);
//
//     // Add notification
//     NotificationService.instance.addNotification(
//       NotificationModel(
//         id: DateTime.now().millisecondsSinceEpoch.toString(),
//         title: 'Check-in thành công',
//         subtitle: '$username - $service',
//         icon: Icons.login,
//         color: Colors.green,
//         timestamp: DateTime.now(),
//         type: NotificationType.checkin,
//       ),
//     );
//   } catch (e) {
//     // Handle error
//   }
// }

// Step 4: Dashboard notification badge is already integrated
// The dashboard shows:
// - Red notification badge with unread count
// - Recent activities from notification service
// - Tap bell to navigate to notifications screen

// Step 5: Profile notifications navigation is already integrated
// Users can access notifications from:
// - Dashboard app bar bell icon
// - Profile page "Notifications" menu item

// Integration Checklist:
// [x] Notification model created
// [x] Notification service created
// [x] Notifications screen created
// [x] Dashboard integration (badge + recent activities)
// [x] Profile integration (navigation)
// [ ] Add route to your main navigation
// [ ] Initialize service in main.dart
// [ ] Add notifications to action handlers
// [ ] Test notifications flow
// [ ] (Optional) Database persistence
// [ ] (Optional) Push notifications

// API Usage Examples:

// Add a notification:
// NotificationService.instance.addNotification(NotificationModel(...));

// Listen to unread count:
// ValueListenableBuilder<int>(
//   valueListenable: NotificationService.instance.unreadCountNotifier,
//   builder: (context, count, _) => Text('$count unread'),
// )

// Listen to all notifications:
// ValueListenableBuilder<List<NotificationModel>>(
//   valueListenable: NotificationService.instance.notificationStream,
//   builder: (context, notifications, _) {
//     return ListView(...);
//   },
// )

// Mark as read:
// NotificationService.instance.markAsRead(notificationId);

// Delete:
// NotificationService.instance.deleteNotification(notificationId);

// Clear all:
// NotificationService.instance.clearAllNotifications();

// Get filtered notifications:
// NotificationService.instance.getUnreadNotifications();
// NotificationService.instance.getNotificationsByType(NotificationType.checkin);

export 'index.dart';
