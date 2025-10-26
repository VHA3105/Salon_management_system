import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:management/screens/catalog/providers/equipment_provider.dart';
import 'package:management/screens/catalog/models/equipment_model.dart';

class EquipmentFormScreen extends StatefulWidget {
  final Equipment? equipment;

  const EquipmentFormScreen({Key? key, this.equipment}) : super(key: key);

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _type;
  late String _status;

  @override
  void initState() {
    super.initState();
    _name = widget.equipment?.name ?? '';
    _type = widget.equipment?.type ?? '';
    _status = widget.equipment?.status ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EquipmentProvider>(context, listen: false);
    final isEdit = widget.equipment != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Sửa thiết bị' : 'Thêm thiết bị')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Tên thiết bị'),
                validator: (value) =>
                    value!.isEmpty ? 'Không được để trống' : null,
                onSaved: (value) => _name = value!,
              ),
              TextFormField(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Loại thiết bị'),
                onSaved: (value) => _type = value ?? '',
              ),
              TextFormField(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Trạng thái'),
                onSaved: (value) => _status = value ?? '',
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'Cập nhật' : 'Thêm mới'),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    if (isEdit) {
                      provider.updateEquipment(
                        Equipment(
                          id: widget.equipment!.id,
                          name: _name,
                          type: _type,
                          status: _status,
                        ),
                      );
                    } else {
                      final newEquipment = Equipment(
                        id: Uuid().v4(),
                        name: _name,
                        type: _type,
                        status: _status,
                      );
                      provider.addEquipment(newEquipment);
                    }

                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
