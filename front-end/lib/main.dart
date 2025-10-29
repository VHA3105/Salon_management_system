import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Theme
import 'utils/app_theme.dart';

// Register Screens
import 'screens/register/sign_in.dart';
import 'screens/register/forgot_password.dart';
import 'screens/register/otp_verification.dart';

// Reports
import 'screens/reports/dashboard.dart';
import 'screens/reports/dashboard_receptionist.dart';
import 'screens/reports/salary_report.dart';
import 'screens/reports/performance_report.dart';
import 'screens/reports/inventory_report.dart';
import 'screens/reports/financial_report.dart';

// Bookings
import 'screens/bookings/booking_calendar.dart';
import 'screens/bookings/appointment.dart';
import 'screens/bookings/appointment_detail.dart';

// Customers
import 'screens/customers/customer_list.dart';
import 'screens/customers/customer_detail.dart';
import 'screens/customers/customer_medical_record.dart';
import 'screens/customers/treatment_plan.dart';
import 'screens/customers/warranty_management.dart';

// Finance
import 'screens/finance/payment.dart';
import 'screens/finance/attendance.dart';
import 'screens/finance/cash_fund.dart';
import 'screens/finance/salary_detail.dart';
import 'screens/finance/approval_management.dart';

// Inventory
import 'screens/inventory/inventory_list.dart';
import 'screens/inventory/inventory_import.dart';
import 'screens/inventory/inventory_alert.dart';

// Profile
import 'screens/profile/profile_page.dart';
import 'screens/profile/profile_info.dart';
import 'screens/profile/edit_profile_info.dart';

// Admin
import 'screens/admin/system_config.dart';

// Catalog (Danh mục)
import 'screens/catalog/catalog_dashboard.dart';
import 'screens/catalog/views/service/service_list.dart';
import 'screens/catalog/views/service/service_detail.dart';
import 'screens/catalog/providers/service_provider.dart';
import 'package:management/screens/catalog/views/buffer_time/buffer_time_list.dart';
import 'package:management/screens/catalog/views/buffer_time/buffer_time_detail.dart';
import 'package:management/screens/catalog/providers/buffer_time_provider.dart';

import 'screens/catalog/views/price/price_list.dart';
import 'screens/catalog/views/price/price_detail.dart';
import 'package:management/screens/catalog/providers/price_provider.dart';
import 'package:management/screens/catalog/views/resource/equipment_list_screen.dart';
import 'package:management/screens/catalog/views/resource/room_list_screen.dart';
import 'package:management/screens/catalog/views/resource/resource_detail_screen.dart';
import 'package:management/screens/catalog/providers/resource_provider.dart';
import 'package:management/screens/catalog/views/service/service_form.dart';
import 'package:management/screens/catalog/views/resource/resource_detail_screen.dart';
import 'package:management/screens/catalog/models/service_model.dart';
import 'package:management/screens/catalog/models/room_model.dart';
import 'package:management/screens/catalog/providers/room_provider.dart';
import 'package:management/screens/catalog/views/resource/room_detail_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
        ChangeNotifierProvider(create: (_) => BufferTimeProvider()),
        ChangeNotifierProvider(create: (_) => PriceProvider()),
        ChangeNotifierProvider(create: (_) => ResourceProvider()),
        ChangeNotifierProvider(create: (_) => RoomProvider()),
      ],
      child: const ManagementApp(),
    ),
  );
}

class ManagementApp extends StatelessWidget {
  const ManagementApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beauty Salon Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: AppTheme.scaffoldBackground,
        fontFamily: 'Roboto',
      ),
      // Màn hình khởi động
      initialRoute: '/',
      routes: {
        // Receptionist Dashboard
        '/dashboard-receptionist': (context) =>
            const ReceptionistDashboardScreen(),

        // Authentication
        '/': (context) => const SignInScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/otp-verification': (context) =>
            const OTPVerificationScreen(phoneNumber: ''),

        // Dashboard chính
        '/home': (context) => const HomeScreen(),
        '/dashboard': (context) => const DashboardScreen(),

        // Bookings
        '/booking-calendar': (context) => const BookingCalendarScreen(),
        '/appointment': (context) => const AppointmentScreen(),
        '/appointment-detail': (context) => const AppointmentDetailScreen(),

        // Customers
        '/customers': (context) => const CustomerListScreen(),
        '/customer-detail': (context) => const CustomerDetailScreen(),
        '/customer-medical-record': (context) =>
            const CustomerMedicalRecordScreen(),
        '/treatment-plan': (context) => const TreatmentPlanScreen(),
        '/warranty-management': (context) => const WarrantyManagementScreen(),

        // Finance
        '/payment': (context) => const PaymentScreen(),
        '/attendance': (context) => const AttendanceScreen(),
        '/cash-fund': (context) => const CashFundScreen(),
        '/salary-detail': (context) => const SalaryDetailScreen(),
        '/approval-management': (context) => const ApprovalManagementScreen(),

        // Inventory
        '/inventory': (context) => const InventoryListScreen(),
        '/inventory-import': (context) => const InventoryImportScreen(),
        '/inventory-alert': (context) => const InventoryAlertScreen(),

        // Reports
        '/salary-report': (context) => const SalaryReportScreen(),
        '/performance-report': (context) => const PerformanceReportScreen(),
        '/inventory-report': (context) => const InventoryReportScreen(),
        '/financial-report': (context) => const FinancialReportScreen(),

        // Profile
        '/profile': (context) => const ProfileScreen(),
        '/profile-info': (context) => const ProfileInfoScreen(),
        '/edit-profile': (context) => const EditProfileInfoScreen(),

        // Admin
        '/system-config': (context) => const SystemConfigScreen(),

        // ✅ Catalog (Danh mục)
        '/catalog-dashboard': (context) => const CatalogDashboard(),
        '/catalog-service-list': (context) => const ServiceListScreen(),
        '/catalog-service-detail': (context) {
          final service = ModalRoute.of(context)!.settings.arguments as Service;
          return ServiceDetailScreen(service: service);
        },
        '/catalog-room-list': (context) => const RoomListScreen(),
        '/catalog-room-detail': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int?;
          return RoomDetailScreen(roomId: id);
        },

        '/price-list': (context) => const PriceListScreen(),
        '/price-detail': (context) => const PriceDetailScreen(),

        '/catalog-room-list': (context) => const RoomListScreen(),
        '/catalog-equipment-list': (context) => const EquipmentListScreen(),
        '/catalog-resource-detail': (context) {
          final idString =
              ModalRoute.of(context)!.settings.arguments as String?;
          final id = idString != null ? int.tryParse(idString) : null;
          return ResourceDetailScreen(resourceId: id);
        },

        '/catalog-buffer-time-list': (context) => const BufferTimeListScreen(),
        '/catalog-buffer-time-detail': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as String?;
          return BufferTimeDetailScreen(bufferTimeId: id);
        },
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const BookingCalendarScreen(),
    const CustomerListScreen(),
    const InventoryListScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Lịch hẹn',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Khách hàng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Kho hàng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Cá nhân',
          ),
        ],
      ),
    );
  }
}
