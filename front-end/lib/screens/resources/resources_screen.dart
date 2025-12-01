import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'resources_provider.dart';
import 'data/resources_api.dart';
import 'resource_form_dialog.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({Key? key}) : super(key: key);

  Future<void> _openCreate(BuildContext context) async {
    final vm = context.read<ResourcesProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => ResourceFormDialog(onCreate: (dto) => vm.create(dto)),
    );
    if (ok == true) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Tạo thành công')));
    }
  }

  Future<void> _openEdit(BuildContext context, ResourceModel m) async {
    final vm = context.read<ResourcesProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => ResourceFormDialog(
        initial: m,
        onUpdate: (dto) => vm.update(m.id, dto),
      ),
    );
    if (ok == true) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cập nhật thành công')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ResourcesProvider()..load(),
      child: Consumer<ResourcesProvider>(
        builder: (context, vm, _) => Scaffold(
          appBar: AppBar(
            title: const Text('Quản lý Phòng/Nguồn lực'),
            actions: [
              IconButton(icon: const Icon(Icons.refresh), onPressed: vm.load),
              IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _openCreate(context)),
            ],
          ),
          body: vm.loading
              ? const Center(child: CircularProgressIndicator())
              : vm.items.isEmpty
                  ? const Center(child: Text('Không có dữ liệu'))
                  : ListView.separated(
                      itemCount: vm.items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final m = vm.items[i];
                        return ListTile(
                          title: Text(m.name),
                          subtitle: Text('ID: ${m.id} • Loại: ${m.type}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => _openEdit(context, m)),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('Xóa nguồn lực'),
                                      content: Text(
                                          'Bạn chắc chắn muốn xóa "${m.name}"?'),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Hủy')),
                                        ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text('Xóa')),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await vm.remove(m.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text('Đã xóa')));
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }
}
