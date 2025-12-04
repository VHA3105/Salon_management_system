import 'app_imports.dart';

void main() {
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ServiceProvider()),
      ChangeNotifierProvider(create: (_) => ResourceProvider()),
      ChangeNotifierProvider(create: (_) => CustomerProvider()),
      ChangeNotifierProvider(create: (_) => AppointmentProvider()),
      ChangeNotifierProvider(create: (_) => CashDrawerProvider()),
      ChangeNotifierProvider(create: (_) => CashProvider()),
      ChangeNotifierProvider(create: (_) => ShiftProvider()),
      ChangeNotifierProvider(create: (_) => ShiftAssignmentProvider()),
      ChangeNotifierProvider(create: (_) => SalaryProvider()),
      ChangeNotifierProvider(create: (_) => SalaryConfigProvider()),
    ],
    child: const ManagementApp(),
  ));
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
      initialRoute: '/',
      routes: {
// ================= AUTH =================
// ================= DASHBOARD =================
// ================ RECEPTIONIST DASHBOARD =================
// ================= CATALOG =================
// ================= APPOINTMENTS =================
// ================= CUSTOMERS =================
// ================= TREATMENT PLAN & WARRANTY =================
        // ================= SHIFT MANAGEMENT =================
        '/shift-list': (context) => const ShiftListScreen(),
        '/shift-form': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final shift = args != null ? args as Shift : null;
          return ShiftFormScreen(shift: shift);
        },
        '/shift-assignment': (context) => const ShiftAssignmentScreen(),
        '/shift-assignment-detail': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final shift = args != null ? args as Shift : null;
          return ShiftAssignmentDetailScreen(shift: shift);
        },
// ================= ATTENDANCE =================
// ================= CASH FUND =================
        '/cash-main': (context) => const CashMainScreen(),
        '/receive-payment': (context) => const ReceivePaymentScreen(),
        '/give-change': (context) => const GiveChangeScreen(),
        '/withdraw-money': (context) => const WithdrawMoneyScreen(),
        '/deposit-money': (context) => const DepositMoneyScreen(),
// ================= SALARY DETAIL =================
// ================= APPROVAL MANAGEMENT =================
// ================= INVENTORY =================
// ================= REPORT =================
        '/report-list': (context) => const ReportListScreen(),
// ================= PROFILE =================
// ================= ADMIN =================
// ================= COMMON =================

        '/dashboard-receptionist': (context) => const DashboardScreen(),
        '/': (context) => const SignInScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/otp-verification': (context) =>
            const OTPVerificationScreen(phoneNumber: ''),
        '/home': (context) => const HomeScreen(),
        '/dashboard': (context) => const DashboardScreen(),

        //appointments
        '/booking-calendar': (context) => const BookingCalendarScreen(),
        '/appointment': (context) => const AppointmentScreen(),
        '/appointment_detail': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map;
          final id = args['appointmentId'] as int;

          return AppointmentDetailScreen(appointmentId: id);
        },

        //customers
        '/customers': (context) => const CustomerListScreen(),
        '/customer-detail': (context) => const CustomerDetailScreen(),
        '/customer-medical-record': (context) =>
            const CustomerMedicalRecordScreen(),

        // treatment plan & warranty
        '/treatment-plan': (context) => const TreatmentPlanScreen(),
        '/warranty-management': (context) => const WarrantyManagementScreen(),

        '/attendance': (context) => const AttendanceScreen(),
        '/cash-fund': (context) => const CashFundScreen(),
        '/salary-detail': (context) => const SalaryDetailScreen(),
        '/approval-management': (context) => const ApprovalManagementScreen(),
        '/inventory': (context) => const InventoryListScreen(),
        '/inventory-import': (context) => const InventoryImportScreen(),
        '/inventory-alert': (context) => const InventoryAlertScreen(),
        '/salary-report': (context) => const SalaryReportScreen(),
        '/performance-report': (context) => const PerformanceReportScreen(),
        '/inventory-report': (context) => const InventoryReportScreen(),
        '/financial-report': (context) => const FinancialReportScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/profile-info': (context) => const ProfileScreen(),
        '/edit-profile': (context) => const EditProfileInfoScreen(),
        '/system-config': (context) => const SystemConfigScreen(),
        '/catalog-dashboard': (context) => const CatalogDashboard(),
        '/catalog-service-list': (context) => const ServiceListScreen(),
        '/catalog-service-detail': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          final service = args != null ? args as Service : null;
          return ServiceDetailScreen(service: service);
        },
        '/catalog-room-list': (context) => const ResourcesListScreen(),
        '/catalog-room-detail': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int?;
          return RoomDetailScreen(resourceId: id);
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
        onTap: (index) => setState(() => _currentIndex = index),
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
