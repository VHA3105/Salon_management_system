// lib/screens/catalog/views/resource/resource_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/resource/models/resource_model.dart';
import 'package:management/screens/resource/resource_provider.dart';

class RoomDetailScreen extends StatefulWidget {
  final int? resourceId;

  const RoomDetailScreen({super.key, this.resourceId});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _codeController;
  String? _selectedRoomType;

  final List<String> _roomTypes = [
    'Phòng gội đầu',
    'Phòng massage',
    'Phòng chăm sóc da',
    'Phòng xông hơi',
    'Phòng VIP',
  ];

  // 🔹 Icon và màu sắc cho từng loại phòng
  final Map<String, Map<String, dynamic>> _roomTypeDetails = {
    'Phòng gội đầu': {
      'icon': Icons.wash,
      'color': const Color(0xFF4FC3F7),
      'gradient': [const Color(0xFF4FC3F7), const Color(0xFF29B6F6)],
    },
    'Phòng massage': {
      'icon': Icons.spa,
      'color': const Color(0xFFBA68C8),
      'gradient': [const Color(0xFFBA68C8), const Color(0xFFAB47BC)],
    },
    'Phòng chăm sóc da': {
      'icon': Icons.face,
      'color': const Color(0xFF4DB6AC),
      'gradient': [const Color(0xFF4DB6AC), const Color(0xFF26A69A)],
    },
    'Phòng xông hơi': {
      'icon': Icons.thermostat,
      'color': const Color(0xFFFFB74D),
      'gradient': [const Color(0xFFFFB74D), const Color(0xFFFFA726)],
    },
    'Phòng VIP': {
      'icon': Icons.king_bed,
      'color': const Color(0xFFF06292),
      'gradient': [const Color(0xFFF06292), const Color(0xFFEC407A)],
    },
  };

  @override
  void initState() {
    super.initState();
    final provider = context.read<ResourceProvider>();

    if (widget.resourceId != null) {
      // Chế độ chỉnh sửa
      final room = provider.getById(widget.resourceId!);
      _nameController = TextEditingController(text: room?.name ?? '');
      _codeController = TextEditingController(text: room?.code ?? '');
      _selectedRoomType = room?.type ?? _roomTypes.first;
    } else {
      // Chế độ thêm mới
      _nameController = TextEditingController();
      _codeController = TextEditingController();
      _selectedRoomType = _roomTypes.first;

      // Tạo mã phòng tự động cho phòng mới
      _codeController.text = 'PHONG${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<ResourceProvider>();

      final newRoom = Resource(
        id: widget.resourceId ?? DateTime.now().millisecondsSinceEpoch,
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        type: _selectedRoomType ?? _roomTypes.first,
      );

      if (widget.resourceId == null) {
        provider.addResource(newRoom);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã thêm phòng "${newRoom.name}"'),
            backgroundColor: const Color(0xFF4DB6AC),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        provider.updateResource(newRoom);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã cập nhật phòng "${newRoom.name}"'),
            backgroundColor: const Color(0xFF6D5D6E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F4),
      appBar: AppBar(
        title: Text(
          widget.resourceId == null ? 'Thêm phòng mới' : 'Chỉnh sửa phòng',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF6D5D6E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (widget.resourceId != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.white),
              onPressed: _showDeleteDialog,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 🔹 Header với thông tin phòng
              if (widget.resourceId != null) _buildRoomHeader(),

              const SizedBox(height: 24),

              // 🔹 Card thông tin phòng
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // 🔹 Mã phòng
                      TextFormField(
                        controller: _codeController,
                        decoration: InputDecoration(
                          labelText: 'Mã phòng',
                          labelStyle: const TextStyle(color: Color(0xFF6D5D6E)),
                          prefixIcon:
                              const Icon(Icons.code, color: Color(0xFF6D5D6E)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFF6D5D6E)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFF6D5D6E)),
                          ),
                        ),
                        style: const TextStyle(fontSize: 16),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Vui lòng nhập mã phòng'
                            : null,
                      ),

                      const SizedBox(height: 20),

                      // 🔹 Tên phòng
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Tên phòng',
                          labelStyle: const TextStyle(color: Color(0xFF6D5D6E)),
                          prefixIcon: const Icon(Icons.meeting_room,
                              color: Color(0xFF6D5D6E)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFF6D5D6E)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFF6D5D6E)),
                          ),
                        ),
                        style: const TextStyle(fontSize: 16),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Vui lòng nhập tên phòng'
                            : null,
                      ),

                      const SizedBox(height: 20),

                      // 🔹 Chọn loại phòng
                      DropdownButtonFormField<String>(
                        value: _selectedRoomType,
                        decoration: InputDecoration(
                          labelText: 'Chọn loại phòng',
                          labelStyle: const TextStyle(color: Color(0xFF6D5D6E)),
                          prefixIcon: const Icon(Icons.category,
                              color: Color(0xFF6D5D6E)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _roomTypes
                            .map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color:
                                              _roomTypeDetails[type]!['color']
                                                  .withOpacity(0.2),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          _roomTypeDetails[type]!['icon'],
                                          color:
                                              _roomTypeDetails[type]!['color'],
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(type),
                                    ],
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedRoomType = value);
                        },
                        validator: (value) =>
                            value == null ? 'Vui lòng chọn loại phòng' : null,
                      ),

                      const SizedBox(height: 30),

                      // 🔹 Nút lưu - ĐÃ SỬA MÀU DỄ NHÌN
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.save,
                              size: 24,
                              color: widget.resourceId == null
                                  ? Colors.white
                                  : Colors.white),
                          label: Text(
                            widget.resourceId == null
                                ? 'THÊM PHÒNG'
                                : 'CẬP NHẬT PHÒNG',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white, // ✅ CHỮ TRẮNG DỄ NHÌN
                            ),
                          ),
                          onPressed: _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.resourceId == null
                                ? const Color(
                                    0xFF4DB6AC) // ✅ MÀU XANH CHO THÊM MỚI
                                : const Color(
                                    0xFF6D5D6E), // ✅ MÀU TÍM CHO CẬP NHẬT
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                            shadowColor: Colors.black.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 🔹 Preview loại phòng
              if (_selectedRoomType != null) ...[
                const SizedBox(height: 24),
                _buildRoomTypePreview(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoomHeader() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _roomTypeDetails[_selectedRoomType]?['gradient'] ??
                [const Color(0xFF6D5D6E), const Color(0xFF4F4A59)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _roomTypeDetails[_selectedRoomType]?['icon'] ??
                    Icons.meeting_room,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mã phòng: ${_codeController.text}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedRoomType!,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomTypePreview() {
    final details = _roomTypeDetails[_selectedRoomType];
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: details?['gradient'] ??
                      [const Color(0xFF6D5D6E), const Color(0xFF4F4A59)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                details?['icon'] ?? Icons.meeting_room,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Loại phòng đã chọn',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedRoomType!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6D5D6E),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa phòng "${_nameController.text}"?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Hủy', style: TextStyle(color: Color(0xFF6D5D6E))),
          ),
          ElevatedButton(
            onPressed: () {
              final provider = context.read<ResourceProvider>();
              provider.deleteResource(widget.resourceId!);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã xóa phòng "${_nameController.text}"'),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
