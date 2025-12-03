import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import 'inventory_import.dart';
import '../inventory/models/stock_receipt.dart';
import 'inventory_history.dart';

class InventoryListScreen extends StatefulWidget {
  const InventoryListScreen({Key? key}) : super(key: key);

  @override
  State<InventoryListScreen> createState() => _InventoryListScreenState();
}

class _InventoryListScreenState extends State<InventoryListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Tất cả';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _products = [
    {
      'name': 'Dầu gội Kerasys',
      'category': 'Dầu gội',
      'sku': 'DG001',
      'stock': 150,
      'minStock': 50,
      'unit': 'chai',
      'price': 250000,
      'expiry': '12/2026',
      'status': 'inStock',
    },
    {
      'name': 'Serum Vitamin C',
      'category': 'Mỹ phẩm',
      'sku': 'MP001',
      'stock': 25,
      'minStock': 30,
      'unit': 'lọ',
      'price': 450000,
      'expiry': '06/2026',
      'status': 'lowStock',
    },
    {
      'name': 'Khăn trải giường',
      'category': 'Vật dụng',
      'sku': 'VD001',
      'stock': 80,
      'minStock': 40,
      'unit': 'cái',
      'price': 150000,
      'expiry': null,
      'status': 'inStock',
    },
    {
      'name': 'Mặt nạ Collagen',
      'category': 'Mỹ phẩm',
      'sku': 'MP002',
      'stock': 5,
      'minStock': 20,
      'unit': 'hộp',
      'price': 350000,
      'expiry': '03/2026',
      'status': 'outOfStock',
    },
  ];

  // Simulate loading data
  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });
  }

  void _navigateToImportScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const InventoryImportScreen(),
      ),
    );
  }

  void _navigateToEditProduct(Map<String, dynamic> product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InventoryImportScreen(
          existingReceipt: StockReceipt(
            id: 0, // ID tạm thời
            productId: product['id'] ?? 0,
            importQuantity: 0, // Để trống cho user nhập
            priceOriginal: product['price']?.toDouble() ?? 0.0,
            dateEntry: DateTime.now(),
            exDate: DateTime.now().add(const Duration(days: 365)),
            note: 'Chỉnh sửa ${product['name']}',
            receiptType: ReceiptType.correction,
          ),
        ),
      ),
    ).then((_) {
      // Reload data khi quay lại
      _refreshData();
    });
  }

// ignore: unused_element
  Widget _buildEditProductForm(Map<String, dynamic> product) {
    final TextEditingController nameController =
        TextEditingController(text: product['name']);
    final TextEditingController stockController =
        TextEditingController(text: product['stock'].toString());
    final TextEditingController priceController =
        TextEditingController(text: product['price'].toString());
    final TextEditingController minStockController =
        TextEditingController(text: product['minStock'].toString());

    return Column(
      children: [
        CustomTextField(
          controller: nameController,
          labelText: 'Tên sản phẩm',
          prefixIcon: Icons.inventory_2,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: stockController,
                labelText: 'Tồn kho',
                prefixIcon: Icons.inventory,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                controller: minStockController,
                labelText: 'Tồn tối thiểu',
                prefixIcon: Icons.warning,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: priceController,
          labelText: 'Giá',
          prefixIcon: Icons.attach_money,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              // Xử lý cập nhật sản phẩm
              _updateProduct(product, {
                'name': nameController.text,
                'stock': int.tryParse(stockController.text) ?? product['stock'],
                'minStock': int.tryParse(minStockController.text) ??
                    product['minStock'],
                'price':
                    double.tryParse(priceController.text) ?? product['price'],
              });
              Navigator.pop(context);
            },
            child: const Text('Cập nhật'),
          ),
        ),
      ],
    );
  }

  void _updateProduct(
      Map<String, dynamic> oldProduct, Map<String, dynamic> newData) {
    setState(() {
      final index = _products.indexWhere((p) => p['sku'] == oldProduct['sku']);
      if (index != -1) {
        _products[index] = {
          ..._products[index],
          ...newData,
        };
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã cập nhật ${newData['name']}'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _showProductDetails(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  const Icon(Icons.inventory_2, color: AppTheme.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                product['name'],
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Danh mục', product['category']),
            _buildDetailRow('SKU', product['sku']),
            _buildDetailRow(
                'Tồn kho', '${product['stock']} ${product['unit']}'),
            _buildDetailRow(
                'Tồn tối thiểu', '${product['minStock']} ${product['unit']}'),
            _buildDetailRow('Giá', _formatPrice(product['price'])),
            if (product['expiry'] != null)
              _buildDetailRow('Hạn sử dụng', product['expiry']),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToEditProduct(product);
            },
            child: const Text('Chỉnh sửa'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}đ';
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _products.where((p) {
      final matchesSearch = p['name'].toString().toLowerCase().contains(
            _searchController.text.toLowerCase(),
          );
      final matchesCategory =
          _selectedCategory == 'Tất cả' || p['category'] == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    final totalValue = _products.fold(
      0.0,
      (sum, item) => sum + (item['stock'] * item['price']),
    );

    final lowStockCount =
        _products.where((p) => p['status'] != 'inStock').length;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Kho hàng',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: AppTheme.primaryColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const InventoryHistoryScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon:
                const Icon(Icons.qr_code_scanner, color: AppTheme.primaryColor),
            onPressed: () {
              _showScanDialog();
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppTheme.primaryColor),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: Column(
                children: [
                  // Stats Summary
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    color: Colors.white,
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            label: 'Tổng mặt hàng',
                            value: '${_products.length}',
                            icon: Icons.inventory_2,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            label: 'Giá trị kho',
                            value:
                                '${(totalValue / 1000000).toStringAsFixed(1)}M',
                            icon: Icons.monetization_on,
                            color: AppTheme.successColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            label: 'Cần nhập',
                            value: '$lowStockCount',
                            icon: Icons.warning,
                            color: lowStockCount > 0
                                ? AppTheme.warningColor
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search and Filter
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    color: Colors.white,
                    child: Column(
                      children: [
                        CustomTextField(
                          controller: _searchController,
                          hintText: 'Tìm kiếm sản phẩm...',
                          prefixIcon: Icons.search,
                          onChanged: (value) {
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildCategoryChip('Tất cả'),
                              const SizedBox(width: 8),
                              _buildCategoryChip('Dầu gội'),
                              const SizedBox(width: 8),
                              _buildCategoryChip('Mỹ phẩm'),
                              const SizedBox(width: 8),
                              _buildCategoryChip('Vật dụng'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Products List - SỬA PHẦN NÀY
                  Expanded(
                    child: filteredProducts.isEmpty
                        ? _buildCustomEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.all(
                                AppConstants.paddingMedium),
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = filteredProducts[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: GestureDetector(
                                  onTap: () => _showProductDetails(product),
                                  child: _buildProductCard(
                                      product), // Nút chỉnh sửa nằm trong đây
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToImportScreen,
        icon: const Icon(Icons.add),
        label: const Text('Nhập hàng'),
        backgroundColor: const Color.fromARGB(255, 58, 179, 183),
      ),
    );
  }

  Widget _buildCustomEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Không tìm thấy sản phẩm',
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hãy thử điều chỉnh bộ lọc hoặc từ khóa tìm kiếm',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              _searchController.clear();
              setState(() {
                _selectedCategory = 'Tất cả';
              });
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Đặt lại bộ lọc'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected)
              const Icon(Icons.check, size: 16, color: Colors.white),
            if (isSelected) const SizedBox(width: 4),
            Text(
              category,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final status = product['status'] as String;
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case 'inStock':
        statusColor = AppTheme.successColor;
        statusText = 'Còn hàng';
        statusIcon = Icons.check_circle;
        break;
      case 'lowStock':
        statusColor = AppTheme.warningColor;
        statusText = 'Sắp hết';
        statusIcon = Icons.warning;
        break;
      case 'outOfStock':
        statusColor = AppTheme.errorColor;
        statusText = 'Hết hàng';
        statusIcon = Icons.error;
        break;
      default:
        statusColor = AppTheme.textSecondary;
        statusText = 'Không xác định';
        statusIcon = Icons.help;
    }

    final stockPercentage =
        (product['stock'] / product['minStock']).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.inventory_2,
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product['name'],
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.infoColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              product['category'],
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.infoColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'SKU: ${product['sku']}',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Stock Info
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tồn kho',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${product['stock']} ${product['unit']}',
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tồn tối thiểu',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${product['minStock']} ${product['unit']}',
                        style: AppTheme.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Giá',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatPrice(product['price']),
                        style: AppTheme.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Stock Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mức tồn kho',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      '${(stockPercentage * 100).toStringAsFixed(0)}%',
                      style: AppTheme.bodySmall.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: stockPercentage,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),

            // Expiry date
            if (product['expiry'] != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 14, color: AppTheme.warningColor),
                    const SizedBox(width: 8),
                    Text(
                      'HSD: ${product['expiry']}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.warningColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),

            // Actions - SỬA PHẦN NÀY
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _navigateToEditProduct(
                        product), // ĐÃ SỬA - truyền product
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Chỉnh sửa'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _navigateToImportScreen,
                    icon: const Icon(Icons.add_shopping_cart, size: 16),
                    label: const Text('Nhập thêm'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showScanDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.qr_code_scanner, color: AppTheme.primaryColor),
            SizedBox(width: 12),
            Text('Quét mã vạch'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_scanner, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('Tính năng quét mã vạch sẽ được phát triển sau'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bộ lọc nâng cao'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tính năng lọc nâng cao sẽ được phát triển sau'),
            SizedBox(height: 16),
            Text('• Lọc theo trạng thái tồn kho'),
            Text('• Lọc theo giá'),
            Text('• Lọc theo hạn sử dụng'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Áp dụng'),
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
