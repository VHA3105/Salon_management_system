# Notification System Documentation

## Overview

The Notification System is a complete Flutter implementation for managing notifications in the Salon Management System. It includes:

1. **NotificationService** - Singleton service for managing notifications
2. **NotificationModel** - Data model for notifications
3. **NotificationsScreen** - UI for displaying notifications with filtering
4. **Dashboard Integration** - Real-time badge showing unread count
5. **Profile Integration** - Navigation to notifications screen

## Architecture

### 1. NotificationModel (`models/notification_model.dart`)

Defines the structure of a notification with:

- `id`: Unique identifier
- `title`: Notification title
- `subtitle`: Notification description
- `icon`: Icon to display
- `color`: Color for theming
- `timestamp`: When notification was created
- `type`: Type of notification (checkin, booking, payment, service, system, alert)
- `isRead`: Read status
- `metadata`: Optional additional data

**Features:**

- `formattedTime`: Returns human-readable time (e.g., "2m", "1h", "15/12")
- `copyWith()`: Creates a modified copy
- Serialization/deserialization (toJson/fromJson)

### 2. NotificationService (`services/notification_service.dart`)

Singleton service managing notification state:

**Key Methods:**

- `addNotification()` - Add single notification
- `addNotifications()` - Add multiple notifications
- `markAsRead()` - Mark notification as read
- `markAllAsRead()` - Mark all as read
- `deleteNotification()` - Delete notification
- `clearAllNotifications()` - Clear all notifications
- `getNotificationsByType()` - Filter by type
- `getUnreadNotifications()` - Get unread only
- `initializeMockData()` - Load test data

**Reactive Updates:**

- `notificationStream` - ValueNotifier for real-time updates
- `unreadCountNotifier` - Track unread count changes

### 3. NotificationsScreen (`notifications_screen.dart`)

Full-featured UI for viewing notifications:

**Features:**

- Display all or only unread notifications
- Filter buttons for all/unread
- Swipe to delete individual notifications
- Mark all as read
- Clear all notifications with confirmation
- Visual indicators (unread dots, color-coded icons)
- Empty state handling
- Time-based sorting (newest first)

**UI Components:**

- AppBar with title and action buttons
- Filter button bar
- Dynamic notification list
- Empty state message
- Delete confirmation dialog

### 4. Dashboard Integration (`../reports/dashboard.dart`)

Modified dashboard to show notifications:

**Changes:**

- Notification bell icon with red badge
- Badge shows unread count (99+ if over 99)
- Click to navigate to notifications screen
- Dynamic recent activities section pulling from NotificationService
- Shows last 3 notifications in real-time

**Code:**

```dart
ValueListenableBuilder<int>(
  valueListenable: notificationService.unreadCountNotifier,
  builder: (context, unreadCount, _) {
    // Build bell icon with badge
  },
)
```

### 5. Profile Integration (`../profile/profile_page.dart`)

Added notification navigation:

**Changes:**

- Notifications list item in profile menu
- Navigates to NotificationsScreen when tapped
- Consistent with other profile menu items

## Usage Examples

### Initialize NotificationService

```dart
final notificationService = NotificationService.instance;

// Initialize with mock data (for testing)
notificationService.initializeMockData();
```

### Add Notifications

```dart
final service = NotificationService.instance;

// Add single notification
service.addNotification(
  NotificationModel(
    id: 'notif_1',
    title: 'Check-in thành công',
    subtitle: 'Nguyễn Văn A - Haircut Service',
    icon: Icons.login,
    color: Colors.green,
    timestamp: DateTime.now(),
    type: NotificationType.checkin,
  ),
);

// Add multiple notifications
service.addNotifications([notification1, notification2]);
```

### Listen to Changes

```dart
// Listen to notification stream
ValueListenableBuilder<List<NotificationModel>>(
  valueListenable: notificationService.notificationStream,
  builder: (context, notifications, _) {
    return ListView.builder(
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        return NotificationTile(notifications[index]);
      },
    );
  },
);

// Listen to unread count
ValueListenableBuilder<int>(
  valueListenable: notificationService.unreadCountNotifier,
  builder: (context, unreadCount, _) {
    return Badge(label: Text(unreadCount.toString()));
  },
);
```

### Mark as Read

```dart
// Mark single notification
service.markAsRead('notif_1');

// Mark all as read
service.markAllAsRead();
```

### Delete Notifications

```dart
// Delete single
service.deleteNotification('notif_1');

// Clear all
service.clearAllNotifications();
```

## Integration in Other Screens

### 1. When Action Events Occur

```dart
// In your check-in handler
Future<void> handleCheckIn() async {
  // ... perform check-in logic

  // Add notification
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
        'userId': userId,
        'timestamp': DateTime.now(),
      },
    ),
  );
}
```

### 2. When Booking is Created

```dart
NotificationService.instance.addNotification(
  NotificationModel(
    id: 'booking_${booking.id}',
    title: 'Lịch hẹn mới',
    subtitle: '${booking.customerName} - ${booking.serviceName}',
    icon: Icons.calendar_today,
    color: Colors.blue,
    timestamp: DateTime.now(),
    type: NotificationType.booking,
    metadata: {'bookingId': booking.id},
  ),
);
```

### 3. When Payment Completes

```dart
NotificationService.instance.addNotification(
  NotificationModel(
    id: 'payment_${payment.id}',
    title: 'Thanh toán hoàn tất',
    subtitle: '${payment.amount} VND',
    icon: Icons.payment,
    color: Colors.orange,
    timestamp: DateTime.now(),
    type: NotificationType.payment,
    metadata: {'paymentId': payment.id, 'amount': payment.amount},
  ),
);
```

## File Structure

```
lib/screens/Notifications/
├── models/
│   └── notification_model.dart      # Notification data model
├── services/
│   └── notification_service.dart    # Notification service (singleton)
├── notifications_screen.dart        # Main notifications UI
└── index.dart                       # Module exports
```

## Styling & Theme

The notification system uses AppTheme constants:

- Colors are applied from `AppTheme` color palette
- Typography follows `AppTheme` text styles
- Spacing uses `AppConstants.paddingMedium`, etc.
- Icons are from `Icons` (Material Icons)

## Future Enhancements

1. **Database Persistence** - Save notifications to SQLite/Firebase
2. **Push Notifications** - Firebase Cloud Messaging integration
3. **Notification Categories** - Group and categorize notifications
4. **Custom Actions** - Add action buttons to notifications
5. **Scheduled Notifications** - Schedule notifications for later
6. **Sound & Vibration** - Audio/haptic feedback
7. **Notification Preferences** - User notification settings
8. **Analytics** - Track notification engagement

## Testing

Initialize mock data on app startup:

```dart
void main() async {
  // ... other initialization
  NotificationService.instance.initializeMockData();
  runApp(const MyApp());
}
```

## Error Handling

The service is built with null-safety and includes:

- Proper null checks
- Empty list handling
- Safe icon/color conversion
- Time formatting with fallback

## Performance Considerations

- Uses `ValueNotifier` for efficient rebuilds
- Only notifies listeners when data changes
- Notifications are stored in memory (consider database for production)
- Supports filtering without full list recreation
