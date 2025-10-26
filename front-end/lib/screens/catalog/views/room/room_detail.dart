import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/models/room_model.dart';
import 'package:management/screens/catalog/providers/room_provider.dart';
import 'package:management/utils/app_navigator.dart';

class RoomDetailScreen extends StatefulWidget {
  final String? roomId;
  const RoomDetailScreen({Key? key, this.roomId}) : super(key: key);

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _capacityController;
  String _type = 'Khác';
  bool _isAvailable = true;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<RoomProvider>(context, listen: false);

    if (widget.roomId != null) {
      final room = provider.getById(widget.roomId!);
      _nameController = TextEditingController(text: room?.name ?? '');
      _descController = TextEditingController(text: room?.description ?? '');
      _capacityController = TextEditingController(
          text: room?.capacity != null ? room!.capacity.toString() : '1');
      _type = room?.type ?? 'Khác';
      _isAvailable = room?.isAvailable ?? true;
    } else {
      _nameController = TextEditingController();
      _descController = TextEditingController();
      _capacityController = TextEditingController(text: '1');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoomProvider>(context, listen: false);
    final isEditing = widget.roomId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Chỉnh sửa Phòng' : 'Thêm Phòng'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên phòng'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nhập tên phòng' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Loại phòng'),
                items: const [
                  DropdownMenuItem(value: 'Massage', child: Text('Massage')),
                  DropdownMenuItem(value: 'Facial', child: Text('Chăm sóc da')),
                  DropdownMenuItem(value: 'Xông hơi', child: Text('Xông hơi')),
                  DropdownMenuItem(value: 'Khác', child: Text('Khác')),
                ],
                onChanged: (val) => setState(() => _type = val!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _capacityController,
                decoration: const InputDecoration(labelText: 'Sức chứa'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nhập sức chứa';
                  }
                  final n = int.tryParse(value);
                  if (n == null || n <= 0) {
                    return 'Sức chứa phải là số dương';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Đang hoạt động'),
                value: _isAvailable,
                onChanged: (val) => setState(() => _isAvailable = val),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final newRoom = Room(
                        id: isEditing
                            ? widget.roomId!
                            : DateTime.now().toString(),
                        name: _nameController.text,
                        type: _type,
                        capacity: int.tryParse(_capacityController.text) ?? 1,
                        description: _descController.text,
                        isAvailable: _isAvailable,
                      );

                      if (isEditing) {
                        provider.updateRoom(newRoom);
                      } else {
                        provider.addRoom(newRoom);
                      }

                      AppNavigator.back(context);
                    }
                  },
                  child: Text(isEditing ? 'Lưu thay đổi' : 'Thêm mới'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
