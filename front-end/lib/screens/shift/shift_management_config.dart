import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './models/shift_model.dart';
import './shift_list_screen.dart';
import './shift_form_screen.dart';
import './shift_assignment_screen.dart';
import './shift_assignment_detail_screen.dart';
import './provider/shift_provider.dart';
import './provider/shift_assignment_provider.dart';

class ShiftManagementConfig {
  // Cấu hình providers
  static List<ChangeNotifierProvider> get providers {
    return [
      ChangeNotifierProvider(create: (_) => ShiftProvider()),
      ChangeNotifierProvider(create: (_) => ShiftAssignmentProvider()),
    ];
  }

  // Cấu hình routes
  static Map<String, WidgetBuilder> get routes {
    return {
      '/shift-list': (context) => const ShiftListScreen(),
      '/shift-form': (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Shift?;
        return ShiftFormScreen(shift: args);
      },
      '/shift-assignment': (context) => const ShiftAssignmentScreen(),
      '/shift-assignment-detail': (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Shift?;
        return ShiftAssignmentDetailScreen(shift: args);
      },
    };
  }

  // Route mặc định
  static const String initialRoute = '/shift-list';
}
