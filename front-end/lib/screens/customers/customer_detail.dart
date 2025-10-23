import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Thông tin Khách hàng',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppTheme.primaryColor),
            onPressed: () {
              // Navigate to edit
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {
              _showMoreOptions(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          children: [
            // Customer Basic Info Card
            CustomCard(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(AppConstants.defaultAvatar),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Nguyễn Văn A',
                    style: AppTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  const AlertBadge(
                    text: 'Đang điều trị',
                    color: AppTheme.successColor,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  const InfoRow(
                    icon: Icons.phone,
                    label: 'Số điện thoại',
                    value: '0901234567',
                  ),
                  const InfoRow(
                    icon: Icons.email,
                    label: 'Email',
                    value: 'nguyenvana@email.com',
                  ),
                  const InfoRow(
                    icon: Icons.cake,
                    label: 'Ngày sinh',
                    value: '15/03/1990',
                  ),
                  const InfoRow(
                    icon: Icons.location_on,
                    label: 'Địa chỉ',
                    value: 'Hà Nội, Việt Nam',
                  ),
                  const InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Lần đầu đến',
                    value: '01/01/2024',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Treatment Progress Card
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tiến trình điều trị',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  const InfoRow(
                    icon: Icons.medical_services,
                    label: 'Dịch vụ hiện tại',
                    value: 'Haircut Package',
                  ),
                  const InfoRow(
                    icon: Icons.event_repeat,
                    label: 'Buổi còn lại',
                    value: '5/10 buổi',
                    valueColor: AppTheme.primaryColor,
                  ),
                  const InfoRow(
                    icon: Icons.person,
                    label: 'KTV phụ trách',
                    value: 'Ms. Sarah',
                  ),
                  const InfoRow(
                    icon: Icons.calendar_month,
                    label: 'Buổi tiếp theo',
                    value: '20/10/2025',
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: 0.5,
                    backgroundColor: AppTheme.primaryLight,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.primaryColor,
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '50% hoàn thành',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Medical Warnings Card (if any)
            CustomCard(
              color: AppTheme.errorColor.withOpacity(0.1),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.warning,
                      color: AppTheme.errorColor,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cảnh báo y tế',
                          style: TextStyle(
                            color: AppTheme.errorColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Dị ứng với sản phẩm chứa Paraben',
                          style: AppTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Quick Actions
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Đặt lịch',
                    icon: Icons.calendar_today,
                    onPressed: () {
                      // Navigate to booking
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Hồ sơ KT',
                    icon: Icons.folder,
                    backgroundColor: AppTheme.infoColor,
                    onPressed: () {
                      // Navigate to medical record
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Lịch sử',
                    icon: Icons.history,
                    isOutlined: true,
                    onPressed: () {
                      // View history
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Liên hệ',
                    icon: Icons.phone,
                    backgroundColor: AppTheme.successColor,
                    onPressed: () {
                      // Make call
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  static void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: AppTheme.primaryColor),
                title: const Text('Chỉnh sửa thông tin'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.medical_services,
                    color: AppTheme.infoColor),
                title: const Text('Xem hồ sơ kỹ thuật'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.history, color: AppTheme.successColor),
                title: const Text('Lịch sử điều trị'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.receipt, color: AppTheme.warningColor),
                title: const Text('Lịch sử thanh toán'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
