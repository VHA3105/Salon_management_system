import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import '../inventory/models/stock_receipt.dart';

class InventoryImportScreen extends StatefulWidget {
  final StockReceipt? existingReceipt;
  final bool isAdditionalImport;

  const InventoryImportScreen({
    Key? key,
    this.existingReceipt,
    this.isAdditionalImport = false,
  }) : super(key: key);

  @override
  State<InventoryImportScreen> createState() => _InventoryImportScreenState();
}

class _InventoryImportScreenState extends State<InventoryImportScreen> {
  final TextEditingController _productSearchController =
      TextEditingController();
  final TextEditingController _importQuantityController =
      TextEditingController();
  final TextEditingController _priceOriginalController =
      TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  final List<Map<String, dynamic>> _importItems = [];
  DateTime _selectedDateEntry = DateTime.now();
  DateTime _selectedExDate = DateTime.now().add(const Duration(days: 365));
  bool _isSubmitting = false;

  // Danh sách sản phẩm từ BE hoặc mock data
  final List<Map<String, dynamic>> _availableProducts = [
    {'id': 1, 'name': 'Dầu gội Kerasys', 'code': 'DG001', 'currentStock': 150},
    {'id': 2, 'name': 'Serum Vitamin C', 'code': 'MP001', 'currentStock': 25},
    {'id': 3, 'name': 'Khăn trải giường', 'code': 'VD001', 'currentStock': 80},
    {'id': 4, 'name': 'Mặt nạ Collagen', 'code': 'MP002', 'currentStock': 5},
    {'id': 5, 'name': 'Sữa tắm Lifebuoy', 'code': 'ST001', 'currentStock': 45},
    {
      'id': 6,
      'name': 'Kem đánh răng P/S',
      'code': 'KDR001',
      'currentStock': 60
    },
  ];

  List<Map<String, dynamic>> _filteredProducts = [];
  Map<String, dynamic>? _selectedProduct;

  @override
  void initState() {
    super.initState();
    _filteredProducts = _availableProducts;

    if (widget.existingReceipt != null) {
      final receipt = widget.existingReceipt!;
      // Tìm sản phẩm từ existing receipt
      final existingProduct = _availableProducts.firstWhere(
        (p) => p['id'] == receipt.productId,
        orElse: () => {
          'id': receipt.productId,
          'name': 'Sản phẩm #${receipt.productId}',
          'code': ''
        },
      );

      _selectedProduct = existingProduct;
      _productSearchController.text = existingProduct['name'];
      _importQuantityController.text = receipt.importQuantity.toString();
      _priceOriginalController.text = receipt.priceOriginal.toString();
      _selectedDateEntry = receipt.dateEntry;
      _selectedExDate = receipt.exDate;
      _noteController.text = receipt.note ?? '';

      if (widget.isAdditionalImport) {
        _importQuantityController.clear();
      }
    }
  }

  void _filterProducts(String query) {
    print('🔍 Đang tìm kiếm: $query');
    print('📦 Số sản phẩm có sẵn: ${_availableProducts.length}');

    setState(() {
      if (query.isEmpty) {
        _filteredProducts = _availableProducts;
      } else {
        _filteredProducts = _availableProducts.where((product) {
          final name = product['name'].toString().toLowerCase();
          final code = product['code'].toString().toLowerCase();
          final id = product['id'].toString();
          final searchLower = query.toLowerCase();

          final matches = name.contains(searchLower) ||
              code.contains(searchLower) ||
              id.contains(searchLower);

          if (matches) {
            print('✅ Tìm thấy: ${product['name']}');
          }

          return matches;
        }).toList();
      }
    });

    print('🎯 Số kết quả: ${_filteredProducts.length}');
  }

  void _selectProduct(Map<String, dynamic> product) {
    setState(() {
      _selectedProduct = product;
      _productSearchController.text = product['name'];
    });
    // Ẩn bàn phím và danh sách gợi ý
    FocusScope.of(context).unfocus();
  }

  void _clearProductSelection() {
    setState(() {
      _selectedProduct = null;
      _productSearchController.clear();
    });
  }

  String get _appBarTitle {
    if (widget.isAdditionalImport) return 'Nhập thêm hàng';
    if (widget.existingReceipt != null) return 'Chỉnh sửa phiếu nhập';
    return 'Nhập kho';
  }

  String get _submitButtonText {
    if (widget.isAdditionalImport) return 'Xác nhận nhập thêm';
    if (widget.existingReceipt != null) return 'Cập nhật phiếu nhập';
    return 'Xác nhận nhập kho';
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = _importItems.fold(
      0.0,
      (sum, item) => sum + (item['importQuantity'] * item['priceOriginal']),
    );

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
        ),
        title: Text(
          _appBarTitle,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body: _isSubmitting
          ? _buildLoadingState()
          : GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Import Info Card
                    _buildImportInfoCard(),
                    const SizedBox(height: 16),

                    // Import Items List
                    _buildImportItemsCard(),
                    const SizedBox(height: 16),

                    // Total Amount
                    _buildTotalAmountCard(totalAmount),
                    const SizedBox(height: 24),

                    // Submit Button
                    _buildSubmitButton(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Đang xử lý...',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildImportInfoCard() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _appBarTitle,
            style: AppTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // Product Search - ĐÃ SỬA: XÓA ABSORBPOINTER
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tìm sản phẩm *',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              // CHỈ CÒN LẠI TextField - KHÔNG CÓ AbsorbPointer
              TextField(
                controller: _productSearchController,
                decoration: InputDecoration(
                  hintText: 'Nhập tên hoặc mã sản phẩm...',
                  prefixIcon:
                      const Icon(Icons.search, color: AppTheme.primaryColor),
                  suffixIcon: _selectedProduct != null
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.red),
                          onPressed: _clearProductSelection,
                        )
                      : null,
                  border: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide:
                        BorderSide(color: AppTheme.primaryColor, width: 2),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onChanged: _filterProducts,
                onTap: () {
                  if (_selectedProduct != null) {
                    _clearProductSelection();
                  }
                },
              ),

              // Dropdown hiển thị kết quả tìm kiếm
              if (_productSearchController.text.isNotEmpty &&
                  _selectedProduct == null)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: _filteredProducts.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(Icons.search_off,
                                  color: Colors.grey.shade400, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Không tìm thấy sản phẩm phù hợp',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: _filteredProducts.length,
                          itemBuilder: (context, index) {
                            final product = _filteredProducts[index];
                            return Material(
                              color: Colors.transparent,
                              child: ListTile(
                                leading: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(Icons.inventory_2,
                                      color: AppTheme.primaryColor, size: 20),
                                ),
                                title: Text(
                                  product['name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Mã: ${product['code']}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      'ID: ${product['id']} • Tồn kho: ${product['currentStock']}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                                dense: true,
                                visualDensity: VisualDensity.compact,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                onTap: () => _selectProduct(product),
                              ),
                            );
                          },
                        ),
                ),

              // Hiển thị sản phẩm đã chọn
              if (_selectedProduct != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppTheme.successColor.withOpacity(0.3),
                        width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.check_circle,
                            color: AppTheme.successColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedProduct!['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.infoColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Mã: ${_selectedProduct!['code']}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.infoColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'ID: ${_selectedProduct!['id']}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.warningColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Tồn kho: ${_selectedProduct!['currentStock']}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.warningColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.clear,
                            size: 18, color: Colors.grey.shade600),
                        onPressed: _clearProductSelection,
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 36, minHeight: 36),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Import Quantity
          CustomTextField(
            controller: _importQuantityController,
            labelText: 'Số lượng nhập *',
            prefixIcon: Icons.format_list_numbered,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập số lượng';
              }
              if (int.tryParse(value) == null || int.parse(value) <= 0) {
                return 'Số lượng phải lớn hơn 0';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Price Original
          CustomTextField(
            controller: _priceOriginalController,
            labelText: 'Giá gốc *',
            prefixIcon: Icons.attach_money,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập giá gốc';
              }
              if (double.tryParse(value) == null || double.parse(value) <= 0) {
                return 'Giá gốc phải lớn hơn 0';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Date Entry
          _buildDatePicker(
            'Ngày nhập kho',
            _selectedDateEntry,
            Icons.calendar_today,
            (picked) {
              if (picked != null) {
                setState(() {
                  _selectedDateEntry = picked;
                });
              }
            },
          ),
          const SizedBox(height: 16),

          // Expiry Date
          _buildDatePicker(
            'Hạn sử dụng',
            _selectedExDate,
            Icons.event_available,
            (picked) {
              if (picked != null) {
                setState(() {
                  _selectedExDate = picked;
                });
              }
            },
          ),
          const SizedBox(height: 16),

          // Note
          CustomTextField(
            controller: _noteController,
            labelText: 'Ghi chú (tùy chọn)',
            prefixIcon: Icons.note_alt,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(String title, DateTime selectedDate, IconData icon,
      Function(DateTime?) onDatePicked) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: selectedDate,
          firstDate: title == 'Hạn sử dụng'
              ? _selectedDateEntry // HSD phải sau ngày nhập
              : DateTime(2020),
          lastDate: title == 'Ngày nhập kho'
              ? _selectedExDate
                  .subtract(const Duration(days: 1)) // Ngày nhập phải trước HSD
              : DateTime(2030),
        );
        if (picked != null) {
          // Kiểm tra ràng buộc
          if (title == 'Ngày nhập kho' &&
              picked
                  .isAfter(_selectedExDate.subtract(const Duration(days: 1)))) {
            _showDateErrorDialog('Ngày nhập kho phải trước hạn sử dụng');
            return;
          }
          if (title == 'Hạn sử dụng' &&
              picked
                  .isBefore(_selectedDateEntry.add(const Duration(days: 1)))) {
            _showDateErrorDialog('Hạn sử dụng phải sau ngày nhập kho');
            return;
          }
          onDatePicked(picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // Hiển thị cảnh báo nếu vi phạm ràng buộc
                  if (title == 'Ngày nhập kho' &&
                      _selectedDateEntry.isAfter(
                          _selectedExDate.subtract(const Duration(days: 1))))
                    const Text(
                      '⚠️ Phải trước HSD',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.errorColor,
                      ),
                    ),
                  if (title == 'Hạn sử dụng' &&
                      _selectedExDate.isBefore(
                          _selectedDateEntry.add(const Duration(days: 1))))
                    const Text(
                      '⚠️ Phải sau ngày nhập',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.errorColor,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildImportItemsCard() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Danh sách',
                style: AppTheme.headlineSmall,
              ),
              ElevatedButton.icon(
                onPressed: _addProductToImport,
                icon: const Icon(Icons.add, size: 20),
                label: const Text(
                  'Thêm sản phẩm',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color.fromARGB(255, 34, 107, 65), // XANH LÁ ĐẬM
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 3,
                  shadowColor:
                      const Color.fromARGB(255, 40, 141, 82).withOpacity(0.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          if (_importItems.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: EmptyState(
                icon: Icons.inventory_2,
                message: 'Chưa có sản phẩm nào',
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _importItems.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final item = _importItems[index];
                return _buildImportItemRow(item, index);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildImportItemRow(Map<String, dynamic> item, int index) {
    final daysRemaining = _calculateDaysRemaining(item['exDate']);

    return Dismissible(
      key: Key('import_item_${item['productId']}_$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppTheme.errorColor,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await _showDeleteConfirmationDialog(item['productName']);
      },
      onDismissed: (direction) {
        setState(() {
          _importItems.removeAt(index);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã xóa ${item['productName']}'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _getStatusColor(daysRemaining),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.inventory_2,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['productName'],
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mã: ${item['productCode']} • ID: ${item['productId']}',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'SL: ${item['importQuantity']} × ${_formatPrice(item['priceOriginal'])}',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'HSD: ${_formatDate(item['exDate'])}',
                        style: AppTheme.bodySmall.copyWith(
                          color: _getExpiryTextColor(daysRemaining),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (daysRemaining != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getStatusColor(daysRemaining),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            daysRemaining > 0 ? 'Còn $daysRemaining ngày' : 'Hết hạn',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatPrice(item['importQuantity'] * item['priceOriginal']),
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                  onPressed: () => _showDeleteItemDialog(index),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Xóa sản phẩm',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalAmountCard(double totalAmount) {
    return CustomCard(
      color: AppTheme.primaryLight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Tổng giá trị nhập kho',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatPrice(totalAmount),
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_importItems.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '${_importItems.length} sản phẩm',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    final bool isValid = _importItems.isNotEmpty;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: isValid ? _showConfirmDialog : null,
        icon: const Icon(Icons.check_circle_outlined, size: 24),
        label: Text(
          _submitButtonText,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isValid
              ? AppTheme.successColor // Màu xanh thành công khi enabled
              : Colors.grey.shade400, // Màu xám khi disabled
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: AppTheme.successColor.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  void _addProductToImport() {
    // Kiểm tra xem đã chọn sản phẩm chưa
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn sản phẩm từ danh sách gợi ý'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // Validate các trường còn lại
    if (_importQuantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập số lượng'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (_priceOriginalController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập giá gốc'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final importQuantity = int.tryParse(_importQuantityController.text);
    final priceOriginal = double.tryParse(_priceOriginalController.text);

    if (importQuantity == null || importQuantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Số lượng phải là số lớn hơn 0'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (priceOriginal == null || priceOriginal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Giá gốc phải là số lớn hơn 0'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // Kiểm tra trùng sản phẩm
    final existingIndex = _importItems
        .indexWhere((item) => item['productId'] == _selectedProduct!['id']);
    if (existingIndex != -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_selectedProduct!['name']} đã có trong danh sách'),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    // Thêm sản phẩm vào danh sách
    setState(() {
      _importItems.add({
        'productId': _selectedProduct!['id'],
        'productName': _selectedProduct!['name'],
        'productCode': _selectedProduct!['code'],
        'importQuantity': importQuantity,
        'priceOriginal': priceOriginal,
        'dateEntry': _selectedDateEntry,
        'exDate': _selectedExDate,
        'note': _noteController.text.trim(),
      });
    });

    // Clear form
    _clearProductSelection();
    _importQuantityController.clear();
    _priceOriginalController.clear();
    _noteController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thêm ${_selectedProduct!['name']}'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  Future<bool> _showDeleteConfirmationDialog(String productName) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa "$productName" khỏi danh sách?'),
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
    return result ?? false;
  }

  void _showDateErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: AppTheme.errorColor),
            SizedBox(width: 8),
            Text('Lỗi ngày tháng'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đã hiểu'),
          ),
        ],
      ),
    );
  }

  void _showDeleteItemDialog(int index) async {
    final shouldDelete =
        await _showDeleteConfirmationDialog(_importItems[index]['productName']);
    if (shouldDelete) {
      setState(() {
        _importItems.removeAt(index);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa sản phẩm'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  void _showConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_submitButtonText),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Số sản phẩm: ${_importItems.length}'),
              const SizedBox(height: 8),
              Text('Ngày nhập: ${_formatDate(_selectedDateEntry)}'),
              const SizedBox(height: 8),
              Text(
                'Tổng giá trị: ${_formatPrice(_importItems.fold(0.0, (sum, item) => sum + (item['importQuantity'] * item['priceOriginal'])))}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                widget.isAdditionalImport
                    ? 'Xác nhận nhập thêm hàng vào kho?'
                    : widget.existingReceipt != null
                        ? 'Xác nhận cập nhật phiếu nhập?'
                        : 'Xác nhận nhập hàng vào kho?',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: _submitImport,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
              ),
              child: Text(_submitButtonText),
            ),
          ],
        );
      },
    );
  }

  void _submitImport() async {
    setState(() {
      _isSubmitting = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isSubmitting = false;
    });

    // Close confirmation dialog if open
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.isAdditionalImport
            ? 'Đã nhập thêm hàng thành công'
            : widget.existingReceipt != null
                ? 'Đã cập nhật phiếu nhập thành công'
                : 'Đã nhập kho thành công'),
        backgroundColor: AppTheme.successColor,
      ),
    );

    // Clear all data and return
    if (mounted) {
      Navigator.pop(context);
    }
  }

  // Helper methods
  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}đ';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  int? _calculateDaysRemaining(DateTime exDate) {
    final now = DateTime.now();
    final difference = exDate.difference(now);
    return difference.inDays;
  }

  Color _getStatusColor(int? daysRemaining) {
    if (daysRemaining == null) return AppTheme.primaryColor;
    if (daysRemaining <= 0) return AppTheme.errorColor;
    if (daysRemaining <= 30) return AppTheme.warningColor;
    return AppTheme.successColor;
  }

  Color _getExpiryTextColor(int? daysRemaining) {
    if (daysRemaining == null) return AppTheme.textSecondary;
    if (daysRemaining <= 0) return AppTheme.errorColor;
    if (daysRemaining <= 30) return AppTheme.warningColor;
    return AppTheme.successColor;
  }

  @override
  void dispose() {
    _productSearchController.dispose();
    _importQuantityController.dispose();
    _priceOriginalController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
