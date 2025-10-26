import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/providers/buffer_time_provider.dart';
import 'package:management/screens/catalog/models/buffer_time_model.dart';
import 'package:management/utils/app_navigator.dart';

class BufferTimeDetailScreen extends StatefulWidget {
  final String? bufferTimeId;

  const BufferTimeDetailScreen({Key? key, this.bufferTimeId}) : super(key: key);

  @override
  State<BufferTimeDetailScreen> createState() => _BufferTimeDetailScreenState();
}

class _BufferTimeDetailScreenState extends State<BufferTimeDetailScreen> {
  late TextEditingController _minutesController;
  late TextEditingController _noteController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<BufferTimeProvider>(context, listen: false);
    _isEditing = widget.bufferTimeId != null;

    if (_isEditing) {
      final existing = provider.getById(widget.bufferTimeId!);
      _minutesController =
          TextEditingController(text: existing?.minutes.toString() ?? '');
      _noteController = TextEditingController(text: existing?.note ?? '');
    } else {
      _minutesController = TextEditingController();
      _noteController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _minutesController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final provider = Provider.of<BufferTimeProvider>(context, listen: false);
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    final note = _noteController.text;

    if (minutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập thời gian hợp lệ')),
      );
      return;
    }

    if (_isEditing) {
      provider.updateBufferTime(
        widget.bufferTimeId!,
        BufferTime(id: widget.bufferTimeId!, minutes: minutes, note: note),
      );
    } else {
      final newId = DateTime.now().millisecondsSinceEpoch.toString();
      provider.addBufferTime(
        BufferTime(id: newId, minutes: minutes, note: note),
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            _isEditing ? 'Đã cập nhật Buffer Time!' : 'Đã thêm Buffer Time!'),
      ),
    );

    AppNavigator.back(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Chỉnh sửa Buffer Time' : 'Thêm Buffer Time'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _minutesController,
              decoration: const InputDecoration(
                labelText: 'Thời gian chờ (phút)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Ghi chú',
                border: OutlineInputBorder(),
              ),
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
    );
  }
}
