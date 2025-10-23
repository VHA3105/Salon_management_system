import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_dropdown.dart';
import '../../widgets/common_widgets.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({Key? key}) : super(key: key);

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Tất cả';

  final List<String> _filterOptions = [
    'Tất cả',
    'Đang điều trị',
    'Hết liệu trình',
    'Bảo hành',
  ];

  // Mock data
  final List<Map<String, dynamic>> _customers = [
    {
      'name': 'Nguyễn Văn A',
      'phone': '0901234567',
      'status': 'Đang điều trị',
      'remainingSessions': 5,
      'totalSessions': 10,
      'lastVisit': '10/10/2025',
      'avatar': AppConstants.defaultAvatar,
    },
    {
      'name': 'Trần Thị B',
      'phone': '0912345678',
      'status': 'Hết liệu trình',
      'remainingSessions': 0,
      'totalSessions': 8,
      'lastVisit': '05/10/2025',
      'avatar': AppConstants.defaultAvatar,
    },
    {
      'name': 'Lê Văn C',
      'phone': '0923456789',
      'status': 'Bảo hành',
      'remainingSessions': 0,
      'totalSessions': 12,
      'lastVisit': '15/09/2025',
      'avatar': AppConstants.defaultAvatar,
    },
    {
      'name': 'Phạm Thị D',
      'phone': '0934567890',
      'status': 'Đang điều trị',
      'remainingSessions': 3,
      'totalSessions': 6,
      'lastVisit': '12/10/2025',
      'avatar': AppConstants.defaultAvatar,
    },
  ];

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
          'Danh sách Khách hàng',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Search and Filter
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Column(
              children: [
                CustomTextField(
                  controller: _searchController,
                  hintText: 'Tìm kiếm khách hàng...',
                  prefixIcon: Icons.search,
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomDropdown<String>(
                        value: _selectedFilter,
                        items: _filterOptions,
                        itemLabel: (item) => item,
                        hintText: 'Lọc theo trạng thái',
                        onChanged: (value) {
                          setState(() {
                            _selectedFilter = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Customer List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingMedium,
              ),
              itemCount: _customers.length,
              itemBuilder: (context, index) {
                final customer = _customers[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildCustomerCard(customer),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        child: CustomButton(
          text: 'Thêm khách hàng mới',
          icon: Icons.person_add,
          onPressed: () {
            // Navigate to add customer
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildCustomerCard(Map<String, dynamic> customer) {
    Color statusColor;
    switch (customer['status']) {
      case 'Đang điều trị':
        statusColor = AppTheme.successColor;
        break;
      case 'Hết liệu trình':
        statusColor = AppTheme.warningColor;
        break;
      case 'Bảo hành':
        statusColor = AppTheme.infoColor;
        break;
      default:
        statusColor = AppTheme.textSecondary;
    }

    return CustomCard(
      onTap: () {
        // Navigate to customer detail
      },
      child: Row(
        children: [
          // Status Indicator
          Container(
            width: 4,
            height: 80,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),

          // Avatar
          CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage(customer['avatar']),
          ),
          const SizedBox(width: 12),

          // Customer Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer['name'],
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  customer['phone'],
                  style: AppTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'Lần cuối: ${customer['lastVisit']}',
                      style: AppTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Treatment Progress
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AlertBadge(
                text: customer['status'],
                color: statusColor,
              ),
              const SizedBox(height: 8),
              if (customer['remainingSessions'] > 0)
                Text(
                  '${customer['remainingSessions']}/${customer['totalSessions']} buổi',
                  style: AppTheme.bodySmall.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
