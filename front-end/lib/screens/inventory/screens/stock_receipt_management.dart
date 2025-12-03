import 'package:flutter/material.dart';
import 'package:management/utils/app_theme.dart';
import 'package:management/widgets/widgets.dart';
import '../models/stock_receipt.dart';
import '../../inventory/inventory_import.dart';
import 'receipt_detail_screen.dart';

class StockReceiptManagementScreen extends StatefulWidget {
  const StockReceiptManagementScreen({Key? key}) : super(key: key);

  @override
  State<StockReceiptManagementScreen> createState() =>
      _StockReceiptManagementScreenState();
}

class _StockReceiptManagementScreenState
    extends State<StockReceiptManagementScreen> {
  List<StockReceipt> _receipts = [];
  final List<StockReceipt> _filteredReceipts = [];
  bool _isLoading = false;
  String _searchQuery = '';
  ReceiptType? _selectedType;
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  Future<void> _loadReceipts() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // Mock data
    final mockReceipts = [
      StockReceipt(
        id: 1,
        productId: 101,
        importQuantity: 100,
        dateEntry: DateTime.now().subtract(const Duration(days: 5)),
        priceOriginal: 25000,
        exDate: DateTime.now().add(const Duration(days: 365)),
        note: 'Nhập lần đầu',
        receiptType: ReceiptType.newImport,
      ),
      StockReceipt(
        id: 2,
        productId: 102,
        importQuantity: 50,
        dateEntry: DateTime.now().subtract(const Duration(days: 2)),
        priceOriginal: 18000,
        exDate: DateTime.now().add(const Duration(days: 180)),
        note: 'Nhập bổ sung',
        receiptType: ReceiptType.additionalImport,
        originalReceiptId: 1,
      ),
      StockReceipt(
        id: 3,
        productId: 103,
        importQuantity: 200,
        dateEntry: DateTime.now(),
        priceOriginal: 32000,
        exDate: DateTime.now().add(const Duration(days: 270)),
        receiptType: ReceiptType.correction,
      ),
      StockReceipt(
        id: 4,
        productId: 104,
        importQuantity: 75,
        dateEntry: DateTime.now().subtract(const Duration(days: 1)),
        priceOriginal: 15000,
        exDate: DateTime.now().add(const Duration(days: 90)),
        note: 'Hàng khuyến mãi',
        receiptType: ReceiptType.newImport,
      ),
    ];

    setState(() {
      _receipts = mockReceipts;
      _filteredReceipts.clear();
      _filteredReceipts.addAll(mockReceipts);
      _isLoading = false;
    });
  }

  void _filterReceipts() {
    setState(() {
      _filteredReceipts.clear();
      _filteredReceipts.addAll(_receipts.where((receipt) {
        final matchesSearch = _searchQuery.isEmpty ||
            receipt.productId.toString().contains(_searchQuery) ||
            receipt.note?.toLowerCase().contains(_searchQuery.toLowerCase()) ==
                true;

        final matchesType =
            _selectedType == null || receipt.receiptType == _selectedType;

        final matchesDate = _selectedStartDate == null ||
            _selectedEndDate == null ||
            (receipt.dateEntry.isAfter(_selectedStartDate!) &&
                receipt.dateEntry.isBefore(_selectedEndDate!));

        return matchesSearch && matchesType && matchesDate;
      }).toList());
    });
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedType = null;
      _selectedStartDate = null;
      _selectedEndDate = null;
      _filteredReceipts.clear();
      _filteredReceipts.addAll(_receipts);
    });
  }

  void _navigateToImport({StockReceipt? receipt, bool isAdditional = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InventoryImportScreen(
          existingReceipt: receipt,
          isAdditionalImport: isAdditional,
        ),
      ),
    ).then((_) {
      _loadReceipts(); // Reload when returning
    });
  }

  void _showReceiptActions(StockReceipt receipt) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading:
                  const Icon(Icons.visibility, color: AppTheme.primaryColor),
              title: const Text('Xem chi tiết'),
              onTap: () {
                Navigator.pop(context);
                _viewReceiptDetail(receipt);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: AppTheme.infoColor),
              title: const Text('Chỉnh sửa'),
              onTap: () {
                Navigator.pop(context);
                _navigateToImport(receipt: receipt);
              },
            ),
            ListTile(
              leading: const Icon(Icons.add, color: AppTheme.successColor),
              title: const Text('Nhập thêm'),
              onTap: () {
                Navigator.pop(context);
                _navigateToImport(receipt: receipt, isAdditional: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppTheme.errorColor),
              title: const Text('Xóa'),
              onTap: () {
                Navigator.pop(context);
                _deleteReceipt(receipt);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _viewReceiptDetail(StockReceipt receipt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReceiptDetailScreen(receipt: receipt),
      ),
    );
  }

  Future<void> _deleteReceipt(StockReceipt receipt) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa phiếu nhập #${receipt.id}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _receipts.removeWhere((r) => r.id == receipt.id);
        _filteredReceipts.removeWhere((r) => r.id == receipt.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã xóa phiếu nhập #${receipt.id}'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  Widget _buildFilterSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Tìm kiếm theo ID, ghi chú...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                    _filterReceipts();
                  },
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: _showFilterDialog,
                tooltip: 'Bộ lọc',
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_hasActiveFilters)
            Wrap(
              spacing: 8,
              children: [
                if (_selectedType != null)
                  Chip(
                    label: Text(_getTypeText(_selectedType!)),
                    onDeleted: () {
                      setState(() {
                        _selectedType = null;
                      });
                      _filterReceipts();
                    },
                  ),
                if (_selectedStartDate != null && _selectedEndDate != null)
                  Chip(
                    label: Text(
                        '${_formatDate(_selectedStartDate!)} - ${_formatDate(_selectedEndDate!)}'),
                    onDeleted: () {
                      setState(() {
                        _selectedStartDate = null;
                        _selectedEndDate = null;
                      });
                      _filterReceipts();
                    },
                  ),
                Chip(
                  label: const Text('Xóa bộ lọc'),
                  deleteIcon: const Icon(Icons.clear),
                  onDeleted: _clearFilters,
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Bộ lọc phiếu nhập'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<ReceiptType?>(
                    value: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Loại phiếu nhập',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Tất cả loại'),
                      ),
                      ...ReceiptType.values.map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(_getTypeText(type)),
                          )),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () async {
                      final range = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        initialDateRange: _selectedStartDate != null &&
                                _selectedEndDate != null
                            ? DateTimeRange(
                                start: _selectedStartDate!,
                                end: _selectedEndDate!)
                            : null,
                      );
                      if (range != null) {
                        setState(() {
                          _selectedStartDate = range.start;
                          _selectedEndDate = range.end;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.date_range),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _selectedStartDate != null &&
                                      _selectedEndDate != null
                                  ? '${_formatDate(_selectedStartDate!)} - ${_formatDate(_selectedEndDate!)}'
                                  : 'Chọn khoảng ngày',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _filterReceipts();
                  },
                  child: const Text('Áp dụng'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildReceiptCard(StockReceipt receipt) {
    final daysRemaining = receipt.exDate.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getTypeColor(receipt.receiptType),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getTypeIcon(receipt.receiptType),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          'Phiếu #${receipt.id} - ID: ${receipt.productId}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'SL: ${receipt.importQuantity} - Giá: ${_formatPrice(receipt.priceOriginal)}'),
            Text('Ngày nhập: ${_formatDate(receipt.dateEntry)}'),
            Text(
                'HSD: ${_formatDate(receipt.exDate)} (${daysRemaining > 0 ? 'Còn $daysRemaining ngày' : 'Đã hết hạn'})',
                style: TextStyle(
                  color: daysRemaining <= 30 ? Colors.red : Colors.green,
                  fontSize: 12,
                )),
            if (receipt.note != null && receipt.note!.isNotEmpty)
              Text('Ghi chú: ${receipt.note!}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'view',
              child: ListTile(
                leading: Icon(Icons.visibility),
                title: Text('Xem chi tiết'),
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit),
                title: Text('Chỉnh sửa'),
              ),
            ),
            const PopupMenuItem(
              value: 'add',
              child: ListTile(
                leading: Icon(Icons.add),
                title: Text('Nhập thêm'),
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Xóa'),
              ),
            ),
          ],
          onSelected: (value) {
            switch (value) {
              case 'view':
                _viewReceiptDetail(receipt);
                break;
              case 'edit':
                _navigateToImport(receipt: receipt);
                break;
              case 'add':
                _navigateToImport(receipt: receipt, isAdditional: true);
                break;
              case 'delete':
                _deleteReceipt(receipt);
                break;
            }
          },
        ),
        onTap: () => _viewReceiptDetail(receipt),
        onLongPress: () => _showReceiptActions(receipt),
      ),
    );
  }

  bool get _hasActiveFilters {
    return _selectedType != null ||
        _selectedStartDate != null ||
        _selectedEndDate != null;
  }

  String _getTypeText(ReceiptType type) {
    switch (type) {
      case ReceiptType.newImport:
        return 'Nhập mới';
      case ReceiptType.additionalImport:
        return 'Nhập thêm';
      case ReceiptType.correction:
        return 'Chỉnh sửa';
      case ReceiptType.export:
        return 'Xuất hàng';
    }
  }

  Color _getTypeColor(ReceiptType type) {
    switch (type) {
      case ReceiptType.newImport:
        return AppTheme.successColor;
      case ReceiptType.additionalImport:
        return AppTheme.infoColor;
      case ReceiptType.correction:
        return AppTheme.warningColor;
      case ReceiptType.export:
        return AppTheme.warningColor;
    }
  }

  IconData _getTypeIcon(ReceiptType type) {
    switch (type) {
      case ReceiptType.newImport:
        return Icons.inventory_2;
      case ReceiptType.additionalImport:
        return Icons.add_circle;
      case ReceiptType.correction:
        return Icons.edit;
      case ReceiptType.export:
        return Icons.outbox;
    }
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}đ';
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final totalQuantity = _filteredReceipts.fold(
        0, (sum, receipt) => sum + receipt.importQuantity);
    final totalValue = _filteredReceipts.fold(
        0.0,
        (sum, receipt) =>
            sum + (receipt.importQuantity * receipt.priceOriginal));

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
          'Quản lý nhập kho',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReceipts,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Section
          _buildFilterSection(),
          const SizedBox(height: 16),

          // Statistics
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildStatCard(
                    'Tổng phiếu', _filteredReceipts.length.toString()),
                const SizedBox(width: 12),
                _buildStatCard('Tổng SL', totalQuantity.toString()),
                const SizedBox(width: 12),
                _buildStatCard('Tổng giá', _formatPrice(totalValue)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Receipts List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredReceipts.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt,
                        message: _hasActiveFilters
                            ? 'Không tìm thấy phiếu nhập phù hợp'
                            : 'Chưa có phiếu nhập nào',
                      )
                    : ListView.builder(
                        itemCount: _filteredReceipts.length,
                        itemBuilder: (context, index) {
                          return _buildReceiptCard(_filteredReceipts[index]);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToImport(),
        icon: const Icon(Icons.add),
        label: const Text('Nhập kho'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
