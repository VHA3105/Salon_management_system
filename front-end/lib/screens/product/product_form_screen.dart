import 'package:flutter/material.dart';
import './models/product_model.dart';
import './services/product_service.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product; // null = Thêm mới, có object = Sửa

  const ProductFormScreen({Key? key, this.product}) : super(key: key);

  @override
  _ProductFormScreenState createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = ProductService();

  late TextEditingController _nameController;
  late TextEditingController _calculationController;
  late TextEditingController _minThresholdController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Gán giá trị ban đầu (nếu là edit)
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _calculationController =
        TextEditingController(text: widget.product?.calculation ?? '');

    // minThreshold là số nên cần chuyển sang String để hiển thị
    String thresholdStr = widget.product?.minThreshold != null
        ? widget.product!.minThreshold.toString()
        : '';
    _minThresholdController = TextEditingController(text: thresholdStr);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _calculationController.dispose();
    _minThresholdController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Chuyển đổi dữ liệu từ form về Model
    int? threshold;
    if (_minThresholdController.text.isNotEmpty) {
      threshold = int.tryParse(_minThresholdController.text);
    }

    final product = Product(
      name: _nameController.text,
      calculation: _calculationController.text,
      minThreshold: threshold,
    );

    try {
      if (widget.product == null) {
        // Thêm mới
        await _service.createProduct(product);
      } else {
        // Cập nhật
        await _service.updateProduct(widget.product!.id!, product);
      }
      if (mounted) Navigator.pop(context, true); // Trả về true để reload list
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Thêm Sản Phẩm' : 'Sửa Sản Phẩm'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Tên sản phẩm
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Tên sản phẩm (*)',
                  hintText: 'VD: Tinh dầu tràm',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Vui lòng nhập tên sản phẩm' : null,
              ),
              const SizedBox(height: 16),

              // Đơn vị tính
              TextFormField(
                controller: _calculationController,
                decoration: const InputDecoration(
                  labelText: 'Đơn vị tính',
                  hintText: 'VD: Chai, Lọ, Gói',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Ngưỡng tối thiểu
              TextFormField(
                controller: _minThresholdController,
                decoration: const InputDecoration(
                  labelText: 'Ngưỡng báo hết hàng (Min Threshold)',
                  hintText: 'VD: 10',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number, // Bàn phím số
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isLoading ? null : _saveProduct,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(_isLoading ? 'Đang lưu...' : 'Lưu Dữ Liệu'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
