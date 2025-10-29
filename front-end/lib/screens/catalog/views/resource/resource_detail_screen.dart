import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/models/resource_model.dart';
import 'package:management/screens/catalog/providers/resource_provider.dart';

class RoomDetailScreen extends StatefulWidget {
  final int? resourceId;

  const RoomDetailScreen({super.key, this.resourceId});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  String? _selectedRoomType;

  // 🔹 Danh sách loại phòng cố định
  final List<String> _roomTypes = [
    'Phòng gội đầu',
    'Phòng massage',
    'Phòng chăm sóc da',
    'Phòng xông hơi',
    'Phòng VIP',
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<ResourceProvider>();
    final room = widget.resourceId != null
        ? provider.getById(widget.resourceId!) ??
            Resource(id: 0, code: '', name: '', type: 'Phòng')
        : Resource(id: 0, code: '', name: '', type: 'Phòng');

    _nameController = TextEditingController(text: room.name);
    _selectedRoomType =
        _roomTypes.contains(room.type) ? room.type : _roomTypes.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<ResourceProvider>();

      Resource? old = widget.resourceId != null
          ? provider.getById(widget.resourceId!)
          : null;

      final newRoom = Resource(
        id: widget.resourceId ?? DateTime.now().millisecondsSinceEpoch,
        code: old?.code ?? '',
        name: _nameController.text.trim(),
        type: _selectedRoomType ?? 'Phòng',
      );

      if (widget.resourceId == null) {
        provider.addResource(newRoom);
      } else {
        provider.updateResource(newRoom);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.resourceId == null ? 'Thêm phòng mới' : 'Chỉnh sửa phòng'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (widget.resourceId != null)
                Text(
                  'Mã phòng: ${widget.resourceId}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              const SizedBox(height: 16),

              // 🔹 Tên phòng
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên phòng'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Vui lòng nhập tên phòng'
                    : null,
              ),

              const SizedBox(height: 16),

              // 🔹 Chọn loại phòng
              DropdownButtonFormField<String>(
                value: _selectedRoomType,
                decoration: const InputDecoration(labelText: 'Chọn loại phòng'),
                items: _roomTypes
                    .map((type) =>
                        DropdownMenuItem(value: type, child: Text(type)))
                    .toList(),
                onChanged: (value) {
                  setState(() => _selectedRoomType = value);
                },
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Lưu phòng'),
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
