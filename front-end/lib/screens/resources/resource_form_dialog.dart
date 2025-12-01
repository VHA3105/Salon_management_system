import 'package:flutter/material.dart';
import 'data/resources_api.dart';

class ResourceFormDialog extends StatefulWidget {
  final ResourceModel? initial;
  final void Function(CreateResourceDto dto)? onCreate;
  final void Function(UpdateResourceDto dto)? onUpdate;

  const ResourceFormDialog(
      {Key? key, this.initial, this.onCreate, this.onUpdate})
      : super(key: key);

  @override
  State<ResourceFormDialog> createState() => _ResourceFormDialogState();
}

class _ResourceFormDialogState extends State<ResourceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _nameCtrl.text = widget.initial!.name;
      _typeCtrl.text = widget.initial!.type;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _typeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    return AlertDialog(
      title: Text(isEdit ? 'Cập nhật phòng/nguồn lực' : 'Tạo phòng/nguồn lực'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
              ),
              TextFormField(
                controller: _typeCtrl,
                decoration: const InputDecoration(
                    labelText: 'Loại (ví dụ: room, bed, machine)'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy')),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            if (isEdit) {
              widget.onUpdate?.call(UpdateResourceDto(
                name: _nameCtrl.text.trim(),
                type: _typeCtrl.text.trim(),
              ));
            } else {
              widget.onCreate?.call(CreateResourceDto(
                name: _nameCtrl.text.trim(),
                type: _typeCtrl.text.trim(),
              ));
            }
            Navigator.pop(context, true);
          },
          child: Text(isEdit ? 'Lưu' : 'Tạo'),
        ),
      ],
    );
  }
}
