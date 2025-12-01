import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/services_model.dart';
import 'data/services_api.dart';
import 'services_provider.dart';
import 'service_form_dialog.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({Key? key}) : super(key: key);

  Future<void> _openCreateDialog(BuildContext context) async {
    final provider = context.read<ServicesProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ServiceFormDialog(
        onCreate: (dto) => provider.create(dto),
      ),
    );
    if (confirmed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tạo dịch vụ thành công')));
    }
  }

  Future<void> _openEditDialog(BuildContext context, ServiceModel m) async {
    final provider = context.read<ServicesProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ServiceFormDialog(
        initial: m,
        onUpdate: (dto) => provider.update(m.id, dto),
      ),
    );
    if (confirmed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật dịch vụ thành công')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ServicesProvider()..load(),
      child: Consumer<ServicesProvider>(
        builder: (context, vm, _) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Quản lý Dịch vụ'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: vm.refresh,
                  tooltip: 'Tải lại',
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _openCreateDialog(context),
                  tooltip: 'Thêm dịch vụ',
                ),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Tìm kiếm theo tên hoặc ID',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (q) => vm.search(q.trim()),
                  ),
                ),
                Expanded(
                  child: vm.loading
                      ? const Center(child: CircularProgressIndicator())
                      : vm.items.isEmpty
                          ? const Center(child: Text('Không có dịch vụ'))
                          : ListView.separated(
                              itemCount: vm.items.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, i) {
                                final m = vm.items[i];
                                return ListTile(
                                  title: Text(m.name),
                                  subtitle: Text(
                                      'ID: ${m.id}  •  Giá: ${m.price}  •  Buffer: ${m.bufferTime} phút'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        onPressed: () =>
                                            _openEditDialog(context, m),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete),
                                        onPressed: () async {
                                          final ok = await showDialog<bool>(
                                            context: context,
                                            builder: (_) => AlertDialog(
                                              title: const Text('Xóa dịch vụ'),
                                              content: Text(
                                                  'Bạn chắc chắn muốn xóa "${m.name}"?'),
                                              actions: [
                                                TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                            context, false),
                                                    child: const Text('Hủy')),
                                                ElevatedButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                            context, true),
                                                    child: const Text('Xóa')),
                                              ],
                                            ),
                                          );
                                          if (ok == true) {
                                            await vm.remove(m.id);
                                            // thông báo
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                                    content: Text(
                                                        'Đã xóa dịch vụ')));
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
