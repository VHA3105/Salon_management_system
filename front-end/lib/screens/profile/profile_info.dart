import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';

class ProfileInfoScreen extends StatelessWidget {
  const ProfileInfoScreen({super.key});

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
          'Profile Information',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          children: [
            // Profile Picture and Basic Info
            CustomCard(
              child: Column(
                children: [
                  const ProfilePicture(),
                  const SizedBox(height: 16),
                  const Text(
                    'Annette Black',
                    style: AppTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Kỹ thuật viên',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Personal Information
            const CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Thông tin cá nhân',
                    style: AppTheme.headlineSmall,
                  ),
                  SizedBox(height: 16),
                  Divider(),
                  InfoRow(
                    icon: Icons.person_outline,
                    label: 'User ID',
                    value: '@annette.me',
                  ),
                  InfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Số điện thoại',
                    value: '(239) 555-0108',
                  ),
                  InfoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: 'demo@mail.com',
                  ),
                  InfoRow(
                    icon: Icons.cake_outlined,
                    label: 'Ngày sinh',
                    value: '15/03/1990',
                  ),
                  InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Địa chỉ',
                    value: 'New York, NYC',
                  ),
                  InfoRow(
                    icon: Icons.badge_outlined,
                    label: 'CCCD',
                    value: '001234567890',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Bank Information
            const CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Thông tin ngân hàng',
                    style: AppTheme.headlineSmall,
                  ),
                  SizedBox(height: 16),
                  Divider(),
                  InfoRow(
                    icon: Icons.account_balance,
                    label: 'Ngân hàng',
                    value: 'Vietcombank',
                  ),
                  InfoRow(
                    icon: Icons.credit_card,
                    label: 'Số tài khoản',
                    value: '1234567890',
                  ),
                  InfoRow(
                    icon: Icons.person_outline,
                    label: 'Chủ tài khoản',
                    value: 'ANNETTE BLACK',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.paddingLarge),

            // Edit Button
            CustomButton(
              text: 'Cập nhật thông tin',
              icon: Icons.edit,
              onPressed: () {
                // Navigate to edit profile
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
