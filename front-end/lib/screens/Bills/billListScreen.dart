import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import 'create_bill_screen.dart';
import 'bill_detail_screen.dart';

class BillListScreen extends StatefulWidget {
  const BillListScreen({Key? key}) : super(key: key);

  @override
  State<BillListScreen> createState() => _BillListScreenState();
}

class _BillListScreenState extends State<BillListScreen> {
  List<Map<String, dynamic>> bills = [];
  List<Map<String, dynamic>> _filteredBills = [];

  // Biến cho chức năng lọc
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'Tất cả';
  final List<String> _statusList = [
    'Tất cả',
    'pending',
    'completed',
    'cancelled'
  ];

  // Biến cho loading và error
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadBills();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // PHƯƠNG THỨC MỞ MÀN HÌNH TẠO HÓA ĐƠN
  void _openCreateBillScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateBillScreen(),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      print('New bill received: $result');
      _addNewBillToList(result);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã thêm hóa đơn mới thành công!'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  // PHƯƠNG THỨC THÊM HÓA ĐƠN MỚI
  void _addNewBillToList(Map<String, dynamic> newBillData) {
    setState(() {
      bills.insert(0, {
        'id': newBillData['id'],
        'customerName': newBillData['customerName'],
        'customerPhone': newBillData['customerPhone'],
        'totalPayment': newBillData['totalPayment'],
        'createdDate': newBillData['createdDate'],
        'invoiceNumber': newBillData['invoiceNumber'] ??
            'HD-${DateTime.now().millisecondsSinceEpoch}',
        'status': newBillData['status'] ?? 'pending',
      });
    });
    _applyFilters(); // Áp dụng filter lại sau khi thêm mới
  }

  // PHƯƠNG THỨC LOAD DANH SÁCH HÓA ĐƠN
  Future<void> _loadBills() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // TODO: Thay thế bằng API call thực tế
      await Future.delayed(const Duration(seconds: 1)); // Giả lập API call

      setState(() {
        bills = [
          {
            'id': 1,
            'customerName': 'Nguyễn Văn A',
            'customerPhone': '0123456789',
            'totalPayment': 500000.0,
            'createdDate': DateTime.now().subtract(const Duration(days: 1)),
            'invoiceNumber': 'HD-001',
            'status': 'completed',
          },
          {
            'id': 2,
            'customerName': 'Trần Thị B',
            'customerPhone': '0987654321',
            'totalPayment': 750000.0,
            'createdDate': DateTime.now().subtract(const Duration(days: 2)),
            'invoiceNumber': 'HD-002',
            'status': 'pending',
          },
          {
            'id': 3,
            'customerName': 'Lê Văn C',
            'customerPhone': '0912345678',
            'totalPayment': 300000.0,
            'createdDate': DateTime.now().subtract(const Duration(days: 3)),
            'invoiceNumber': 'HD-003',
            'status': 'completed',
          },
          {
            'id': 4,
            'customerName': 'Phạm Thị D',
            'customerPhone': '0933445566',
            'totalPayment': 1200000.0,
            'createdDate': DateTime.now().subtract(const Duration(days: 4)),
            'invoiceNumber': 'HD-004',
            'status': 'cancelled',
          },
        ];
        _filteredBills = List.from(bills);
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Lỗi khi tải danh sách hóa đơn: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // PHƯƠNG THỨC LỌC DỮ LIỆU
  void _applyFilters() {
    String searchText = _searchController.text.toLowerCase();

    setState(() {
      _filteredBills = bills.where((bill) {
        // Lọc theo search text
        bool matchesSearch = bill['customerName']
                .toLowerCase()
                .contains(searchText) ||
            bill['invoiceNumber'].toLowerCase().contains(searchText) ||
            (bill['customerPhone']?.toString().contains(searchText) ?? false);

        // Lọc theo status
        bool matchesStatus =
            _selectedStatus == 'Tất cả' || bill['status'] == _selectedStatus;

        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  // PHƯƠNG THỨC MỞ CHI TIẾT HÓA ĐƠN
  void _openBillDetail(Map<String, dynamic> bill) async {
    // Debug: in ra dữ liệu bill để kiểm tra
    print('Opening bill detail with data: $bill');

    // Đảm bảo bill có id
    if (bill['id'] == null) {
      print('ERROR: Bill không có ID');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lỗi: Hóa đơn không có ID'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BillDetailScreen(
          billId: bill['id']!, // TRUYỀN billId BẮT BUỘC
        ),
      ),
    );

    // Xử lý khi trở về từ màn hình chi tiết
    if (result == true) {
      _loadBills(); // Reload lại danh sách
    }
  }

  // WIDGET HIỂN THỊ BỘ LỌC
  Widget _buildFilterSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tìm kiếm & Lọc',
            style: AppTheme.headlineSmall,
          ),
          const SizedBox(height: 12),

          // Search field
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm theo tên, số điện thoại, mã hóa đơn...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Status filter
          Row(
            children: [
              const Text(
                'Trạng thái:',
                style: AppTheme.bodyMedium,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButton<String>(
                  value: _selectedStatus,
                  isExpanded: true,
                  items: _statusList.map((String status) {
                    return DropdownMenuItem<String>(
                      value: status,
                      child: Text(_getStatusText(status)),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedStatus = newValue!;
                    });
                    _applyFilters();
                  },
                ),
              ),
            ],
          ),

          // Filter results info
          const SizedBox(height: 8),
          Text(
            'Tìm thấy ${_filteredBills.length} hóa đơn',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Danh sách hóa đơn',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadBills,
          ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingIndicator()
          : _errorMessage.isNotEmpty
              ? _buildErrorState()
              : Column(
                  children: [
                    // Filter section
                    Padding(
                      padding: const EdgeInsets.all(AppConstants.paddingMedium),
                      child: _buildFilterSection(),
                    ),

                    // Bills list
                    Expanded(
                      child: _filteredBills.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppConstants.paddingMedium,
                              ),
                              itemCount: _filteredBills.length,
                              itemBuilder: (context, index) {
                                final bill = _filteredBills[index];
                                return _buildBillItem(bill);
                              },
                            ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateBillScreen,
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Đang tải danh sách hóa đơn...'),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppTheme.errorColor,
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage,
            style: AppTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadBills,
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: 80,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Không tìm thấy hóa đơn nào',
            style: AppTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _searchController.text.isEmpty && _selectedStatus == 'Tất cả'
                ? 'Nhấn nút + để tạo hóa đơn đầu tiên'
                : 'Thử thay đổi điều kiện tìm kiếm',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBillItem(Map<String, dynamic> bill) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openBillDetail(bill), // THÊM TÍNH NĂNG CLICK VÀO ĐÂY
        child: CustomCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      bill['invoiceNumber'] ?? 'N/A',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(bill['status']).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getStatusText(bill['status']),
                        style: AppTheme.bodySmall.copyWith(
                          color: _getStatusColor(bill['status']),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  bill['customerName'],
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (bill['customerPhone'] != null &&
                    bill['customerPhone'] != 'N/A')
                  Text(
                    bill['customerPhone'],
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDate(bill['createdDate']),
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      '${_formatCurrency(bill['totalPayment'])}đ',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // CÁC PHƯƠNG THỨC HỖ TRỢ
  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return AppTheme.successColor;
      case 'pending':
        return AppTheme.warningColor;
      case 'cancelled':
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'completed':
        return 'Đã hoàn thành';
      case 'pending':
        return 'Đang chờ';
      case 'cancelled':
        return 'Đã hủy';
      case 'Tất cả':
        return 'Tất cả';
      default:
        return status;
    }
  }
}
