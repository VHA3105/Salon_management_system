# Shift Attendance Screen

This folder contains a simple Flutter screen to allow employees to check-in and check-out for a shift.

Files:

- `shift_attendance_screen.dart` — UI screen with shift selection and check-in/check-out buttons.
- `shift_attendance_service.dart` — lightweight mock service that simulates shift data and actions.
- `shift_model.dart` — simple data model for a shift.

How to use

- Import and register the route in your `main.dart` or navigation router:

```dart
import 'screens/shift_attendance/shift_attendance_screen.dart';

routes: {
  ShiftAttendanceScreen.routeName: (_) => ShiftAttendanceScreen(),
}
```

- Run the app and navigate to `/shift-attendance` or push the `ShiftAttendanceScreen`.

Quick access (AppBar)

You can place quick-access check-in/check-out icons in an `AppBar` by using the `QuickShiftActions` widget:

```dart
import 'screens/shift_attendance/quick_shift_actions.dart';

AppBar(
  title: Text('My App'),
  actions: [
    QuickShiftActions(),
  ],
)
```

When users tap an icon they'll see a confirmation dialog; after confirming a SnackBar shows the mock result.
