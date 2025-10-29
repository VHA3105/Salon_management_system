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
  late TextEditingController _codeController;
  String _type = 'Thiết bị';

  @override
  void initState() {
    super.initState();
    final provider = context.read<ResourceProvider>();
    final resource = provider.resources.firstWhere(
      (r) => r.id == widget.resourceId,
      orElse: () => Resource(id: 0, code: '', name: '', type: 'Thiết bị'),
    );

    _nameController = TextEditingController(text: resource.name);
    _codeController = TextEditingController(text: resource.code);
    _type = resource.type;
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

      // 🧠 Nếu là thêm mới → tự sinh mã code
      String code = _codeController.text.trim();
      if (widget.resourceId == null || code.isEmpty) {
        final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
        code = _type == 'Phòng'
            ? 'RM${timestamp.substring(timestamp.length - 4)}'
            : 'EQ${timestamp.substring(timestamp.length - 4)}';
      }

      final newResource = Resource(
        id: widget.resourceId ?? DateTime.now().millisecondsSinceEpoch,
        code: code,
        name: _nameController.text.trim(),
        type: _type,
      );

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
                decoration: const InputDecoration(labelText: 'Loại tài nguyên'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(labelText: 'Mã tài nguyên'),
                readOnly: true, // ✅ FE tự sinh, không cho nhập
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
