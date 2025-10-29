import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/room_model.dart';
import '../../providers/room_provider.dart';
import '../../providers/resource_provider.dart';

class RoomDetailScreen extends StatefulWidget {
  final int? roomId;
  const RoomDetailScreen({Key? key, this.roomId}) : super(key: key);

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _typeController;
  late TextEditingController _capacityController;
  List<int> _selectedEquipments = [];

  @override
  void initState() {
    super.initState();
    final roomProvider = context.read<RoomProvider>();
    final room =
        widget.roomId != null ? roomProvider.getById(widget.roomId!) : null;

    _nameController = TextEditingController(text: room?.name ?? '');
    _typeController = TextEditingController(text: room?.type ?? '');
    _capacityController =
        TextEditingController(text: room?.capacity.toString() ?? '');
    _selectedEquipments = room?.equipmentIds ?? [];
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final room = Room(
        id: widget.roomId ?? DateTime.now().millisecondsSinceEpoch,
        name: _nameController.text,
        type: _typeController.text,
        capacity: int.tryParse(_capacityController.text) ?? 0,
        equipmentIds: _selectedEquipments,
      );

      final provider = context.read<RoomProvider>();
      if (widget.roomId == null) {
        provider.addRoom(room);
      } else {
        provider.updateRoom(room);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resourceProvider = Provider.of<ResourceProvider>(context);
    final equipments = resourceProvider.getEquipments();

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết phòng')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên phòng'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Nhập tên phòng' : null,
              ),
              TextFormField(
                controller: _typeController,
                decoration: const InputDecoration(labelText: 'Loại phòng'),
              ),
              TextFormField(
                controller: _capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Sức chứa'),
              ),
              const SizedBox(height: 16),
              const Text('Chọn thiết bị cho phòng:'),
              Wrap(
                spacing: 8,
                children: equipments.map((eq) {
                  final selected = _selectedEquipments.contains(eq.id);
                  return FilterChip(
                    label: Text(eq.name),
                    selected: selected,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedEquipments.add(eq.id);
                        } else {
                          _selectedEquipments.remove(eq.id);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Lưu'),
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
