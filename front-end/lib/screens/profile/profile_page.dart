import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import 'my_account.dart';
import '../Salary Commission/employee_salary_detail_screen.dart';
import '../user_shift/calendar_schedule_screen.dart';
import 'help_center_screen.dart';
import '../Notifications/notifications_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {
              // Navigate to settings
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          children: [
            // Profile Picture and Name
            const CustomCard(
              child: Column(
                children: [
                  ProfilePicture(),
                  SizedBox(height: 16),
                  Text(
                    'Annette Black',
                    style: AppTheme.headlineMedium,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Kỹ thuật viên',
                    style: AppTheme.bodyMedium,
                  ),
                  SizedBox(height: 16),
                  Divider(),
                  SizedBox(height: 16),
                  // Info Rows
                  InfoRow(
                    icon: Icons.person_outline,
                    label: 'User ID',
                    value: '@annette.me',
                  ),
                  InfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: '(239) 555-0108',
                  ),
                  InfoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: 'demo@mail.com',
                  ),
                  InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value: 'New York, NYC',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Menu Items
            ListItemCard(
              leading: const Icon(Icons.account_circle_outlined,
                  color: AppTheme.primaryColor),
              title: 'My Account',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const MyAccountScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            ListItemCard(
              leading: const Icon(Icons.calendar_today_outlined,
                  color: AppTheme.primaryColor),
              title: 'My Schedule',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CalendarScheduleScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            ListItemCard(
              leading: const Icon(Icons.payments_outlined,
                  color: AppTheme.primaryColor),
              title: 'Salary & Commission',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EmployeeSalaryDetailScreen(
                      employeeId: 'EMP001',
                      employeeName: 'Annette Black',
                      position: 'Kỹ thuật viên',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            ListItemCard(
              leading: const Icon(Icons.notifications_outlined,
                  color: AppTheme.primaryColor),
              title: 'Notifications',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            ListItemCard(
              leading:
                  const Icon(Icons.help_outline, color: AppTheme.primaryColor),
              title: 'Help Center',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HelpCenterScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            ListItemCard(
              leading: const Icon(Icons.logout, color: AppTheme.errorColor),
              title: 'Log Out',
              onTap: () {
                // Handle logout
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class ProfilePicture extends StatelessWidget {
  const ProfilePicture({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.primaryLight,
              width: 3,
            ),
          ),
          child: const CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage(AppConstants.defaultAvatar),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: IconButton(
              icon: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
              onPressed: () {
                // Handle photo upload
              },
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
            ),
          ),
        ),
      ],
    );
  }
}
