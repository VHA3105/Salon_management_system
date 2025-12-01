import 'package:flutter/material.dart';
import 'data/services_model.dart';
import 'data/services_api.dart';
import '../resources/data/resources_api.dart';

class ServiceFormDialog extends StatefulWidget {
  final ServiceModel? initial;
  final void Function(CreateServiceDto dto)? onCreate;
  final void Function(UpdateServiceDto dto)? onUpdate;

  const ServiceFormDialog(
      {Key? key, this.initial, this.onCreate, this.onUpdate})
      : super(key: key);

  @override
  State<ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<ServiceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _bufferCtrl = TextEditingController();

  bool _loadingResources = true;
  String? _loadError;
  List<ResourceModel> _resources = [];
  final Set<int> _selectedResourceIds = {};

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _nameCtrl.text = widget.initial!.name;
      _priceCtrl.text = widget.initial!.price.toString();
      _bufferCtrl.text = widget.initial!.bufferTime.toString();
      // nếu initial có resources, set trước
      _selectedResourceIds.addAll(widget.initial!.resourceIds);
    }
    _loadResources();
    // nếu cần đồng bộ lại selected từ findOne (đầy đủ quan hệ)
    if (widget.initial != null && widget.initial!.resourceIds.isEmpty) {
      _loadInitialDetail(widget.initial!.id);
    }
  }

  Future<void> _loadResources() async {
    setState(() {
      _loadingResources = true;
      _loadError = null;
    });
    try {
      final api = ResourcesApi();
      _resources = await api.findAll();
    } catch (e) {
      _loadError = e.toString();
    } finally {
      setState(() {
        _loadingResources = false;
      });
    }
  }

  Future<void> _loadInitialDetail(int id) async {
    try {
      final api = ServicesApi();
      final full = await api.findOne(id);
      setState(() {
        _selectedResourceIds
          ..clear()
          ..addAll(full.resourceIds);
      });
    } catch (_) {
      // ignore silently
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _bufferCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    return AlertDialog(
      title: Text(isEdit ? 'Cập nhật dịch vụ' : 'Tạo dịch vụ'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Tên dịch vụ'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
                ),
                TextFormField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Giá'),
                  validator: (v) =>
                      (v == null || num.tryParse(v.trim()) == null)
                          ? 'Nhập số hợp lệ'
                          : null,
                ),
                TextFormField(
                  controller: _bufferCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Buffer time (phút)'),
                  validator: (v) =>
                      (v == null || num.tryParse(v.trim()) == null)
                          ? 'Nhập số hợp lệ'
                          : null,
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Chọn Resource',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                const SizedBox(height: 8),
                if (_loadingResources)
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: CircularProgressIndicator(),
                  )
                else if (_loadError != null)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(_loadError!,
                        style: const TextStyle(color: Colors.red)),
                  )
                else
                  Container(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: Scrollbar(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _resources.length,
                        itemBuilder: (context, i) {
                          final r = _resources[i];
                          final checked = _selectedResourceIds.contains(r.id);
                          return CheckboxListTile(
                            value: checked,
                            dense: true,
                            title: Text(r.name),
                            subtitle: Text(
                                'ID: ${r.id}${r.type != null ? ' • ${r.type}' : ''}'),
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _selectedResourceIds.add(r.id);
                                } else {
                                  _selectedResourceIds.remove(r.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ),
                if (!_loadingResources && _resources.isNotEmpty)
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _selectedResourceIds
                          ..clear()
                          ..addAll(_resources.map((e) => e.id))),
                        child: const Text('Chọn tất cả'),
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _selectedResourceIds.clear()),
                        child: const Text('Bỏ chọn'),
                      ),
                    ],
                  ),
              ],
            ),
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
            final price = num.parse(_priceCtrl.text.trim());
            final buffer = num.parse(_bufferCtrl.text.trim());
            final resourceIds = _selectedResourceIds.toList();

            if (isEdit) {
              widget.onUpdate?.call(UpdateServiceDto(
                name: _nameCtrl.text.trim(),
                price: price,
                bufferTime: buffer,
                resourceIds: resourceIds,
              ));
            } else {
              widget.onCreate?.call(CreateServiceDto(
                name: _nameCtrl.text.trim(),
                price: price,
                bufferTime: buffer,
                resourceIds: resourceIds,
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
