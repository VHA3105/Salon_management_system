import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/models/resource_model.dart';
import 'package:management/screens/catalog/providers/resource_provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_model.dart';

class ServiceDetailScreen extends StatefulWidget {
  final Service? service;

  const ServiceDetailScreen({super.key, this.service});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _bufferController;

  List<Resource> _selectedRooms = [];
  List<String> _selectedUsedItems = [];
  String? _selectedRoomType;

  // 🔹 Dữ liệu giả lập cho "tài nguyên sử dụng"
  final List<String> _fakeUsedItems = [
    'Tinh dầu dưỡng tóc',
    'Mặt nạ dưỡng da',
    'Dầu massage',
    'Khăn ấm',
    'Muối tắm thảo dược',
  ];

  @override
  void initState() {
    super.initState();
    final s = widget.service;
    _nameController = TextEditingController(text: s?.name ?? '');
    _priceController = TextEditingController(text: s?.price.toString() ?? '');
    _bufferController =
        TextEditingController(text: s?.bufferTime.toString() ?? '');

    _selectedRooms = List.from(s?.rooms ?? []);
    _selectedUsedItems = List.from(s?.usedItems ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _bufferController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<ServiceProvider>();

      final newService = Service(
        id: widget.service?.id ?? DateTime.now().millisecondsSinceEpoch,
        name: _nameController.text.trim(),
        price: double.tryParse(_priceController.text.trim()) ?? 0,
        bufferTime: int.tryParse(_bufferController.text.trim()) ?? 0,
        rooms: _selectedRooms,
        usedItems: _selectedUsedItems,
      );

      if (widget.service == null) {
        provider.addService(newService);
      } else {
        provider.updateService(newService);
      }

      Navigator.pop(context);
    }
  }

  void _toggleRoom(Resource r) {
    setState(() {
      if (_selectedRooms.contains(r)) {
        _selectedRooms.remove(r);
      } else {
        _selectedRooms.add(r);
      }
    });
  }

  void _toggleUsedItem(String item) {
    setState(() {
      if (_selectedUsedItems.contains(item)) {
        _selectedUsedItems.remove(item);
      } else {
        _selectedUsedItems.add(item);
      }
    });
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Color(0xFF5D4177),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required TextInputType keyboardType,
    required String? Function(String?) validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(color: Color(0xFF333333)),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF8B6BAB)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE8E0F5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE8E0F5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF8B6BAB), width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildRoomTypeDropdown(List<String> roomTypes) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: _selectedRoomType,
        items: roomTypes
            .map((type) => DropdownMenuItem(
                  value: type,
                  child: Text(
                    type,
                    style: const TextStyle(color: Color(0xFF333333)),
                  ),
                ))
            .toList(),
        decoration: InputDecoration(
          labelText: 'Loại phòng',
          labelStyle: const TextStyle(color: Color(0xFF8B6BAB)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE8E0F5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE8E0F5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF8B6BAB), width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        onChanged: (value) {
          setState(() {
            _selectedRoomType = value;
            _selectedRooms.clear();
          });
        },
        validator: (value) => value == null ? 'Vui lòng chọn loại phòng' : null,
      ),
    );
  }

  Widget _buildRoomSelection(List<Resource> filteredRooms) {
    if (filteredRooms.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded,
                color: Colors.orange.shade600, size: 20),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Không có phòng nào thuộc loại này',
                style: TextStyle(color: Color(0xFF666666)),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E0F5)),
      ),
      child: Column(
        children: filteredRooms.map((r) {
          final selected = _selectedRooms.contains(r);
          return Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: const Color(0xFFE8E0F5),
                  width: r == filteredRooms.last ? 0 : 1,
                ),
              ),
            ),
            child: CheckboxListTile(
              title: Text(
                r.name,
                style: const TextStyle(color: Color(0xFF333333)),
              ),
              value: selected,
              onChanged: (_) => _toggleRoom(r),
              activeColor: const Color(0xFF8B6BAB),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              tileColor: Colors.transparent,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUsedItemsSelection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E0F5)),
      ),
      child: Column(
        children: _fakeUsedItems.map((item) {
          final selected = _selectedUsedItems.contains(item);
          return Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: const Color(0xFFE8E0F5),
                  width: item == _fakeUsedItems.last ? 0 : 1,
                ),
              ),
            ),
            child: CheckboxListTile(
              title: Text(
                item,
                style: const TextStyle(color: Color(0xFF333333)),
              ),
              value: selected,
              onChanged: (_) => _toggleUsedItem(item),
              activeColor: const Color(0xFF8B6BAB),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resourceProvider = context.watch<ResourceProvider>();
    final allResources = resourceProvider.resources;

    final roomTypes = allResources
        .where((r) => r.type.toLowerCase().contains('phòng'))
        .map((r) => r.type)
        .toSet()
        .toList();

    final filteredRooms = _selectedRoomType == null
        ? <Resource>[]
        : allResources.where((r) => r.type == _selectedRoomType).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.service == null ? 'Thêm dịch vụ mới' : 'Chỉnh sửa dịch vụ',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF8B6BAB),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8F4FF),
              Color(0xFFF0E8FF),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                // --- Thông tin dịch vụ ---
                _buildSectionHeader('Thông tin dịch vụ'),
                _buildInputField(
                  controller: _nameController,
                  label: 'Tên dịch vụ',
                  keyboardType: TextInputType.text,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Vui lòng nhập tên'
                      : null,
                ),
                _buildInputField(
                  controller: _priceController,
                  label: 'Giá (VNĐ)',
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Nhập giá dịch vụ'
                      : null,
                ),
                _buildInputField(
                  controller: _bufferController,
                  label: 'Thời gian chuẩn bị (phút)',
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Nhập thời gian chuẩn bị'
                      : null,
                ),

                const SizedBox(height: 8),

                // --- Chọn loại phòng ---
                _buildSectionHeader('Loại phòng'),
                _buildRoomTypeDropdown(roomTypes),

                // --- Danh sách phòng tương ứng ---
                if (_selectedRoomType != null) ...[
                  _buildSectionHeader('Chọn phòng cụ thể'),
                  _buildRoomSelection(filteredRooms),
                ],

                // --- Chọn tài nguyên sử dụng ---
                _buildSectionHeader('Tài nguyên sử dụng'),
                _buildUsedItemsSelection(),

                // --- Nút lưu ---
                Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 24),
                  height: 56,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.spa_rounded, size: 24),
                    label: Text(
                      widget.service == null
                          ? 'TẠO DỊCH VỤ'
                          : 'CẬP NHẬT DỊCH VỤ',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B6BAB),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: const Color(0xFF8B6BAB).withOpacity(0.3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
