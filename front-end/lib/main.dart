import 'app_imports.dart';

void main() {
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ServiceProvider()),
      ChangeNotifierProvider(create: (_) => ResourceProvider()),
      ChangeNotifierProvider(create: (_) => CustomerProvider()),
      ChangeNotifierProvider(create: (_) => AppointmentProvider()),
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
        '/appointment-detail': (context) {
          final arguments = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>?;
          final appointmentId = arguments?['appointmentId'] as int?;

          if (appointmentId == null) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text("Appointment ID is required"),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              ),
            );
          }

          return AppointmentDetailScreen(appointmentId: appointmentId);
        },

        //customers
        '/customers': (context) => const CustomerListScreen(),
        '/customer-detail': (context) => const CustomerDetailScreen(),
        '/customer-medical-record': (context) =>
            const CustomerMedicalRecordScreen(),

        // treatment plan & warranty
        '/treatment-plan': (context) => const TreatmentPlanScreen(),
        '/warranty-management': (context) => const WarrantyManagementScreen(),

        // finance
        // finance
        '/payment': (context) {
          final arguments = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>?;

          if (arguments == null ||
              arguments['billId'] == null ||
              arguments['invoiceData'] == null ||
              arguments['initialTotal'] == null) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text(
                      "Thiếu thông tin thanh toán",
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Quay lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          return PaymentScreen(
            billId: arguments['billId'] as int,
            invoiceData: arguments['invoiceData'] as Map<String, dynamic>,
            initialTotal: arguments['initialTotal'] as double,
          );
        },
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
        '/profile-info': (context) => const ProfileInfoScreen(),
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
