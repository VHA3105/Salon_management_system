import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import '../inventory/models/stock_receipt.dart';
import 'components/import_items_card.dart';
import 'components/date_picker_field.dart';
import '../../services/inventory_service.dart';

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
  ReceiptType _selectedReceiptType = ReceiptType.newImport;
  final TextEditingController _sellingPriceController = TextEditingController();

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
      // Set selected product so product info is available in UI
      _selectedProduct = existingProduct;
      _productSearchController.text = existingProduct['name'];

      // If this is a correction receipt, we should show product info
      // and let the user input correction values (do NOT prefill from the receipt)
      if (receipt.receiptType == ReceiptType.correction) {
        _selectedReceiptType = ReceiptType.correction;
        // Clear quantity/price so user can enter current values
        _importQuantityController.clear();
        _priceOriginalController.clear();
        _noteController.text = '';
      } else {
        // For other receipt types (editing a real import), prefill fields
        _importQuantityController.text = receipt.importQuantity.toString();
        _priceOriginalController.text = receipt.priceOriginal.toString();
        _selectedDateEntry = receipt.dateEntry;
        _selectedExDate = receipt.exDate;
        _noteController.text = receipt.note ?? '';

        // When editing an existing import receipt, prefill the import item list
        _selectedReceiptType = receipt.receiptType;
        _importItems.add({
          'productId': receipt.productId,
          'productName': existingProduct['name'],
          'importQuantity': receipt.importQuantity,
          'priceOriginal': receipt.priceOriginal,
          'dateEntry': receipt.dateEntry,
          'exDate': receipt.exDate,
          'note': receipt.note,
        });

        if (widget.isAdditionalImport) {
          _importQuantityController.clear();
        }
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
    if (widget.existingReceipt != null &&
        _selectedReceiptType == ReceiptType.correction)
      return 'Phiếu chỉnh sửa';
    if (widget.existingReceipt != null) return 'Chỉnh sửa phiếu nhập';
    if (_selectedReceiptType == ReceiptType.export) return 'Phiếu xuất hàng';
    if (_selectedReceiptType == ReceiptType.correction)
      return 'Phiếu chỉnh sửa';
    return 'Phiếu nhập hàng';
  }

  String get _submitButtonText {
    if (widget.isAdditionalImport) return 'Xác nhận nhập thêm';
    if (_selectedReceiptType == ReceiptType.export) return 'Xác nhận xuất hàng';
    if (_selectedReceiptType == ReceiptType.correction)
      return 'Xác nhận chỉnh sửa';
    if (widget.existingReceipt != null) return 'Cập nhật phiếu nhập';
    return 'Xác nhận nhập hàng';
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
        actions: [],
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
                    ImportItemsCard(
                      importItems: _importItems,
                      onAddPressed: _addProductToImport,
                      onConfirmDelete: (index) => _showDeleteConfirmationDialog(
                          _importItems[index]['productName']),
                      onDeleteConfirmed: (index) {
                        final name = _importItems[index]['productName'];
                        setState(() {
                          _importItems.removeAt(index);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Đã xóa $name'),
                            backgroundColor: AppTheme.successColor,
                          ),
                        );
                      },
                      formatPrice: _formatPrice,
                      formatDate: _formatDate,
                      calculateDaysRemaining: (item) =>
                          _calculateDaysRemaining(item['exDate']),
                      getStatusColor: _getStatusColor,
                      getExpiryTextColor: _getExpiryTextColor,
                    ),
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
          const SizedBox(height: 8),

          // Transaction type (Import / Export)
          Row(
            children: [
              const Text(
                'Loại giao dịch: ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 12),
              DropdownButton<ReceiptType>(
                value: _selectedReceiptType,
                items: const [
                  DropdownMenuItem(
                    value: ReceiptType.newImport,
                    child: Text('Nhập hàng'),
                  ),
                  DropdownMenuItem(
                    value: ReceiptType.additionalImport,
                    child: Text('Nhập thêm'),
                  ),
                  DropdownMenuItem(
                    value: ReceiptType.correction,
                    child: Text('Phiếu chỉnh sửa'),
                  ),
                  DropdownMenuItem(
                    value: ReceiptType.export,
                    child: Text('Xuất hàng'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedReceiptType = v);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Product Search - ĐÃ SỬA: XÓA ABSORBPOINTER
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tìm sản phẩm *',
                style: const TextStyle(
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

          // Selling Price (only for import/additionalImport)
          if (_selectedReceiptType == ReceiptType.newImport ||
              _selectedReceiptType == ReceiptType.additionalImport) ...[
            CustomTextField(
              controller: _sellingPriceController,
              labelText: 'Giá bán *',
              prefixIcon: Icons.price_check,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập giá bán';
                }
                if (double.tryParse(value) == null ||
                    double.parse(value) <= 0) {
                  return 'Giá bán phải lớn hơn 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
          ],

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DatePickerField(
          title: title,
          selectedDate: selectedDate,
          icon: icon,
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: selectedDate,
              firstDate:
                  title == 'Hạn sử dụng' ? _selectedDateEntry : DateTime(2020),
              lastDate: title == 'Ngày nhập kho'
                  ? _selectedExDate.subtract(const Duration(days: 1))
                  : DateTime(2030),
            );
            if (picked != null) {
              // Kiểm tra ràng buộc
              if (title == 'Ngày nhập kho' &&
                  picked.isAfter(
                      _selectedExDate.subtract(const Duration(days: 1)))) {
                _showDateErrorDialog('Ngày nhập kho phải trước hạn sử dụng');
                return;
              }
              if (title == 'Hạn sử dụng' &&
                  picked.isBefore(
                      _selectedDateEntry.add(const Duration(days: 1)))) {
                _showDateErrorDialog('Hạn sử dụng phải sau ngày nhập kho');
                return;
              }
              onDatePicked(picked);
            }
          },
        ),
        // Warnings (kept here to preserve previous behavior)
        if (title == 'Ngày nhập kho' &&
            _selectedDateEntry
                .isAfter(_selectedExDate.subtract(const Duration(days: 1))))
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              '⚠️ Phải trước HSD',
              style: TextStyle(fontSize: 10, color: AppTheme.errorColor),
            ),
          ),
        if (title == 'Hạn sử dụng' &&
            _selectedExDate
                .isBefore(_selectedDateEntry.add(const Duration(days: 1))))
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              '⚠️ Phải sau ngày nhập',
              style: TextStyle(fontSize: 10, color: AppTheme.errorColor),
            ),
          ),
      ],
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
            style: const TextStyle(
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

    // For import vouchers, check selling price
    if ((_selectedReceiptType == ReceiptType.newImport ||
            _selectedReceiptType == ReceiptType.additionalImport) &&
        _sellingPriceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập giá bán'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final importQuantity = int.tryParse(_importQuantityController.text);
    final priceOriginal = double.tryParse(_priceOriginalController.text);
    final sellingPrice = _sellingPriceController.text.isNotEmpty
        ? double.tryParse(_sellingPriceController.text)
        : null;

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

    if (sellingPrice != null && sellingPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Giá bán phải là số lớn hơn 0'),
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
        'sellingPrice': sellingPrice,
        'dateEntry': _selectedDateEntry,
        'exDate': _selectedExDate,
        'note': _noteController.text.trim(),
      });
    });

    // Clear form
    _clearProductSelection();
    _importQuantityController.clear();
    _priceOriginalController.clear();
    _sellingPriceController.clear();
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

  // Deletion is handled by the ImportItemsCard component via callbacks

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
    // Persist receipts to InventoryService
    for (final item in _importItems) {
      InventoryService.instance.addReceipt(
        productId: item['productId'],
        importQuantity: item['importQuantity'],
        dateEntry: item['dateEntry'],
        priceOriginal: item['priceOriginal'],
        exDate: item['exDate'],
        note: item['note'],
        receiptType: _selectedReceiptType,
        originalReceiptId: widget.existingReceipt?.id,
      );

      // Update mock product stock locally
      final prodIndex =
          _availableProducts.indexWhere((p) => p['id'] == item['productId']);
      if (prodIndex != -1) {
        final current =
            (_availableProducts[prodIndex]['currentStock'] ?? 0) as int;
        if (_selectedReceiptType == ReceiptType.export) {
          final newStock = (current - item['importQuantity']).clamp(0, 9999999);
          _availableProducts[prodIndex]['currentStock'] = newStock;
        } else {
          _availableProducts[prodIndex]['currentStock'] =
              current + item['importQuantity'];
        }
      }
    }

    // Show success message depending on type
    final msg = _selectedReceiptType == ReceiptType.export
        ? 'Đã xuất hàng thành công'
        : widget.isAdditionalImport
            ? 'Đã nhập thêm hàng thành công'
            : widget.existingReceipt != null
                ? 'Đã cập nhật phiếu nhập thành công'
                : 'Đã nhập kho thành công';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppTheme.successColor,
      ),
    );

    // Clear local items and return
    setState(() {
      _importItems.clear();
    });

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
    _sellingPriceController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
