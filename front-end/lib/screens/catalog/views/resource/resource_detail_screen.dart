import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/models/resource_model.dart';
import 'package:management/screens/catalog/providers/resource_provider.dart';

class ResourceDetailScreen extends StatefulWidget {
  final int? resourceId;

  const ResourceDetailScreen({super.key, this.resourceId});

  @override
  State<ResourceDetailScreen> createState() => _ResourceDetailScreenState();
}

class _ResourceDetailScreenState extends State<ResourceDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  String _type = 'Thiết bị';

  @override
  void initState() {
    super.initState();
    final provider = context.read<ResourceProvider>();
    final resource = provider.resources.firstWhere(
        (r) => r.id == widget.resourceId,
        orElse: () => Resource(id: 0, name: '', type: 'Thiết bị'));

    _nameController = TextEditingController(text: resource.name);
    _type = resource.type;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final newResource = Resource(
        id: widget.resourceId ?? DateTime.now().millisecondsSinceEpoch,
        name: _nameController.text.trim(),
        type: _type,
      );

      final provider = context.read<ResourceProvider>();
      if (widget.resourceId == null) {
        provider.addResource(newResource);
      } else {
        provider.updateResource(newResource);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.resourceId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Chỉnh sửa tài nguyên' : 'Thêm tài nguyên'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên tài nguyên'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Vui lòng nhập tên' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'Phòng', child: Text('Phòng')),
                  DropdownMenuItem(value: 'Thiết bị', child: Text('Thiết bị')),
                ],
                onChanged: (value) => setState(() => _type = value!),
                decoration: const InputDecoration(labelText: 'Loại'),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'Lưu thay đổi' : 'Thêm mới'),
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
