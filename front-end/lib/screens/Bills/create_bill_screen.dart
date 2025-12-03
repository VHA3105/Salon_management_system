import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import './bill_model.dart';

class CreateBillScreen extends StatefulWidget {
  const CreateBillScreen({Key? key}) : super(key: key);

  @override
  State<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  final _formKey = GlobalKey<FormState>();

  final int _userId = 1;
  int? _customerId;
  String _nameUser = '';
  String _customerPhone = '';
  final List<BillDetailItem> _details = [];

  // Mock data for selection
  final List<Map<String, dynamic>> _availableItems = [
    {
      'id': 1,
      'name': 'Cắt tạo kiểu',
      'type': ItemType.SERVICE,
      'price': 300000,
      'category': 'Hair'
    },
    {
      'id': 2,
      'name': 'Gội đầu dưỡng sinh',
      'type': ItemType.SERVICE,
      'price': 250000,
      'category': 'Hair'
    },
    {
      'id': 3,
      'name': 'Uốn tóc',
      'type': ItemType.SERVICE,
      'price': 500000,
      'category': 'Hair'
    },
    {
      'id': 4,
      'name': 'Nhuộm tóc',
      'type': ItemType.SERVICE,
      'price': 600000,
      'category': 'Hair'
    },
    {
      'id': 5,
      'name': 'Dầu gội thảo dược',
      'type': ItemType.PRODUCT,
      'price': 150000,
      'category': 'Product'
    },
    {
      'id': 6,
      'name': 'Dầu xả keratin',
      'type': ItemType.PRODUCT,
      'price': 180000,
      'category': 'Product'
    },
    {
      'id': 7,
      'name': 'Serum dưỡng tóc',
      'type': ItemType.PRODUCT,
      'price': 200000,
      'category': 'Product'
    },
    {
      'id': 8,
      'name': 'Gói chăm sóc VIP',
      'type': ItemType.PLAN,
      'price': 1000000,
      'category': 'Plan'
    },
  ];

  // Filter states
  String _selectedCategory = 'Tất cả';
  final List<String> _categories = ['Tất cả', 'Hair', 'Product', 'Plan'];
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final filteredItems = _getFilteredItems();

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => _showExitConfirmation(context),
        ),
        title: const Text(
          'Tạo hóa đơn mới',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            children: [
              // Customer Information
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin khách hàng',
                      style: AppTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Tên khách hàng *',
                      hintText: 'Nhập tên khách hàng',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập tên khách hàng';
                        }
                        return null;
                      },
                      onChanged: (value) => _nameUser = value,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      label: 'Số điện thoại',
                      hintText: 'Nhập số điện thoại',
                      keyboardType: TextInputType.phone,
                      onChanged: (value) => _customerPhone = value,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      label: 'Mã khách hàng (tuỳ chọn)',
                      hintText: 'Nhập mã khách hàng',
                      keyboardType: TextInputType.number,
                      onChanged: (value) => _customerId =
                          value.isNotEmpty ? int.tryParse(value) : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Bill Items
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Dịch vụ & Sản phẩm',
                          style: AppTheme.headlineSmall,
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle,
                              color: AppTheme.primaryColor, size: 32),
                          onPressed: () => _showAddItemDialog(filteredItems),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_details.isEmpty)
                      _buildEmptyState()
                    else
                      ..._details.asMap().entries.map(
                          (entry) => _buildBillItem(entry.value, entry.key)),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    _buildTotalSection(),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              _buildActionButtons(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredItems() {
    var items = _availableItems;

    // Filter by category
    if (_selectedCategory != 'Tất cả') {
      items =
          items.where((item) => item['category'] == _selectedCategory).toList();
    }

    // Filter by search
    if (_searchController.text.isNotEmpty) {
      final searchLower = _searchController.text.toLowerCase();
      items = items
          .where((item) =>
              item['name'].toString().toLowerCase().contains(searchLower))
          .toList();
    }

    return items;
  }

  Widget _buildTextField({
    required String label,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 64,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Chưa có dịch vụ/sản phẩm nào',
            style: AppTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Nhấn nút + để thêm dịch vụ/sản phẩm',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBillItem(BillDetailItem item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.scaffoldBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          _buildItemTypeIcon(item.typeItem),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.itemName,
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mã #${item.itemId} • ${_getItemTypeLabel(item.typeItem)}',
                  style: AppTheme.bodySmall,
                ),
                if (item.discountPercent > 0)
                  Text(
                    'Giảm giá: ${item.discountPercent}%',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.successColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                // Quantity selector
                Row(
                  children: [
                    const Text(
                      'Số lượng: ',
                      style: AppTheme.bodySmall,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.borderColor),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, size: 18),
                            onPressed: () =>
                                _updateQuantity(index, item.quantity - 1),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                          ),
                          SizedBox(
                            width: 30,
                            child: Text(
                              item.quantity.toString(),
                              textAlign: TextAlign.center,
                              style: AppTheme.bodySmall.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add, size: 18),
                            onPressed: () =>
                                _updateQuantity(index, item.quantity + 1),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_formatCurrency(item.finalPrice)}đ',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              if (item.discountPercent > 0)
                Text(
                  '${_formatCurrency(item.price * item.quantity)}đ',
                  style: AppTheme.bodySmall.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: AppTheme.textSecondary,
                  ),
                ),
              if (item.quantity > 1)
                Text(
                  '${_formatCurrency(item.price)}đ x ${item.quantity}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            icon:
                const Icon(Icons.delete, color: AppTheme.errorColor, size: 20),
            onPressed: () => _removeItem(index),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalSection() {
    final double subtotal =
        _details.fold(0, (sum, item) => sum + item.finalPrice);
    final double totalDiscount = _details.fold(
        0,
        (sum, item) =>
            sum + (item.price * item.discountPercent / 100 * item.quantity));

    return Column(
      children: [
        _buildTotalRow('Tạm tính:', '${_formatCurrency(subtotal)}đ'),
        if (totalDiscount > 0)
          _buildTotalRow('Giảm giá:', '-${_formatCurrency(totalDiscount)}đ'),
        const Divider(),
        _buildTotalRow(
          'Tổng thanh toán:',
          '${_formatCurrency(subtotal)}đ',
          isTotal: true,
        ),
      ],
    );
  }

  Widget _buildTotalRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold)
                : AppTheme.bodyMedium,
          ),
          Text(
            value,
            style: isTotal
                ? AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  )
                : AppTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog(List<Map<String, dynamic>> filteredItems) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            insetPadding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Thêm dịch vụ/sản phẩm',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),

                  // Search and Filter
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Tìm kiếm...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (value) => setDialogState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _selectedCategory,
                        items: _categories.map((String category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            _selectedCategory = value!;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Items List
                  Flexible(
                    child: SizedBox(
                      height: 400,
                      child: filteredItems.isEmpty
                          ? const Center(
                              child: Text('Không tìm thấy kết quả'),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: _buildItemTypeIcon(
                                        item['type'] as ItemType),
                                    title: Text(item['name'] as String),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${_formatCurrency(item['price'] as double)}đ • ${_getItemTypeLabel(item['type'] as ItemType)}',
                                        ),
                                        Text(
                                          'Danh mục: ${item['category']}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                    trailing: const Icon(Icons.add),
                                    onTap: () {
                                      Navigator.pop(context);
                                      _showItemDetailsDialog(item);
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Đóng'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showItemDetailsDialog(Map<String, dynamic> item) {
    double discount = 0;
    int quantity = 1;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(item['name'] as String),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Giá: ${_formatCurrency(item['price'] as double)}đ'),
                Text('Loại: ${_getItemTypeLabel(item['type'] as ItemType)}'),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Giảm giá (%)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setDialogState(() {
                      discount = double.tryParse(value) ?? 0;
                    });
                  },
                ),
                const SizedBox(height: 12),
                const Text('Số lượng:'),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () {
                        setDialogState(() {
                          if (quantity > 1) quantity--;
                        });
                      },
                    ),
                    Text(
                      quantity.toString(),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        setDialogState(() {
                          quantity++;
                        });
                      },
                    ),
                  ],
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
                  _addBillItem(
                    BillDetailItem(
                      itemId: item['id'] as int,
                      typeItem: item['type'] as ItemType,
                      price: item['price'] as double,
                      discountPercent: discount,
                      itemName: item['name'] as String,
                      quantity: quantity,
                    ),
                  );
                },
                child: const Text('Thêm'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _addBillItem(BillDetailItem item) {
    setState(() {
      _details.add(item);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thêm ${item.itemName}'),
        backgroundColor: AppTheme.successColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _updateQuantity(int index, int newQuantity) {
    if (newQuantity < 1) return;

    setState(() {
      _details[index] = BillDetailItem(
        itemId: _details[index].itemId,
        typeItem: _details[index].typeItem,
        price: _details[index].price,
        discountPercent: _details[index].discountPercent,
        itemName: _details[index].itemName,
        quantity: newQuantity,
      );
    });
  }

  void _removeItem(int index) {
    setState(() {
      _details.removeAt(index);
    });
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        CustomButton(
          text: 'Tạo hóa đơn',
          icon: Icons.save,
          onPressed: _createBill,
        ),
        const SizedBox(height: 12),
        CustomButton(
          text: 'Hủy',
          icon: Icons.cancel,
          variant: ButtonVariant.outlined,
          onPressed: () => _showExitConfirmation(context),
        ),
      ],
    );
  }

  void _showExitConfirmation(BuildContext context) {
    if (_details.isNotEmpty || _nameUser.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Xác nhận'),
          content:
              const Text('Bạn có chắc muốn hủy? Thông tin chưa lưu sẽ bị mất.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Ở lại'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Đóng dialog
                Navigator.pop(context); // Đóng màn hình tạo hóa đơn
              },
              child: const Text('Hủy', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    } else {
      Navigator.pop(context); // Đóng màn hình tạo hóa đơn
    }
  }

  void _createBill() async {
    if (_nameUser.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập tên khách hàng'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (_details.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng thêm ít nhất một dịch vụ/sản phẩm'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Calculate total payment
      final double totalPayment =
          _details.fold(0, (sum, item) => sum + item.finalPrice);

      // TODO: Gọi API thực tế ở đây
      // final response = await BillApi.createBill(billData);

      // Giả lập API call
      await Future.delayed(const Duration(seconds: 2));

      // Close loading dialog
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tạo hóa đơn thành công!'),
          backgroundColor: AppTheme.successColor,
          duration: Duration(seconds: 2),
        ),
      );

      // QUAN TRỌNG: Chỉ pop MỘT lần và trả về dữ liệu
      final Map<String, dynamic> newBillData = {
        'id': DateTime.now().millisecondsSinceEpoch, // ID tạm thời
        'customerName': _nameUser,
        'customerPhone': _customerPhone.isNotEmpty ? _customerPhone : 'N/A',
        'totalPayment': totalPayment,
        'createdDate': DateTime.now(),
        'invoiceNumber': 'HD-${DateTime.now().millisecondsSinceEpoch}',
        'status': 'pending',
        'details': _details
            .map((item) => {
                  'itemId': item.itemId,
                  'itemName': item.itemName,
                  'type': item.typeItem.toString(),
                  'price': item.price,
                  'quantity': item.quantity,
                  'discountPercent': item.discountPercent,
                  'finalPrice': item.finalPrice,
                })
            .toList(),
      };

      print('New Bill Created: $newBillData');

      // QUAN TRỌNG: Pop về màn hình trước đó và trả về dữ liệu
      Navigator.of(context).pop(newBillData);
    } catch (error) {
      // Close loading nếu có lỗi
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi khi tạo hóa đơn: $error'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Widget _buildItemTypeIcon(ItemType type) {
    IconData icon;
    Color color;

    switch (type) {
      case ItemType.SERVICE:
        icon = Icons.medical_services;
        color = AppTheme.primaryColor;
        break;
      case ItemType.PRODUCT:
        icon = Icons.shopping_bag;
        color = AppTheme.successColor;
        break;
      case ItemType.PLAN:
        icon = Icons.assignment;
        color = AppTheme.warningColor;
        break;
      default:
        icon = Icons.category;
        color = AppTheme.textSecondary;
    }

    return Icon(icon, color: color, size: 24);
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  String _getItemTypeLabel(ItemType type) {
    switch (type) {
      case ItemType.SERVICE:
        return 'Dịch vụ';
      case ItemType.PRODUCT:
        return 'Sản phẩm';
      case ItemType.PLAN:
        return 'Gói cước';
      default:
        return 'Khác';
    }
  }
}
