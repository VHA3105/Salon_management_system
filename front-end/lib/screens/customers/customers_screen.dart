import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'customers_provider.dart';
import 'data/customers_model.dart';
import 'customer_form_dialog.dart';

class CustomersScreen extends StatelessWidget {
  const CustomersScreen({Key? key}) : super(key: key);

  Future<void> _create(BuildContext context) async {
    final vm = context.read<CustomersProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => CustomerFormDialog(
        onCreate: (dto) async => await vm.create(dto),
      ),
    );
    if (ok == true) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đã tạo')));
      await vm.load();
    }
  }

  Future<void> _edit(BuildContext context, CustomerModel c) async {
    final vm = context.read<CustomersProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => CustomerFormDialog(
        initial: c,
        onUpdate: (dto) async => await vm.update(c.id, dto),
      ),
    );
    if (ok == true) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đã cập nhật')));
      await vm.load();
    }
  }

  Future<void> _delete(BuildContext context, CustomerModel c) async {
    final vm = context.read<CustomersProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa khách hàng'),
        content: Text('Xóa "${c.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa')),
        ],
      ),
    );
    if (confirm == true) {
      await vm.remove(c.id);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đã xóa')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CustomersProvider()..load(),
      child: Consumer<CustomersProvider>(
        builder: (context, vm, _) => Scaffold(
          appBar: AppBar(
            title: const Text('Quản lý Khách hàng'),
            actions: [
              IconButton(icon: const Icon(Icons.refresh), onPressed: vm.load),
              IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _create(context)),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText:
                        'Tìm kiếm (tên / phone / nguồn / địa chỉ / ghi chú)',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: vm.search,
                  onChanged: (q) {
                    if (q.trim().isEmpty) vm.load();
                  },
                ),
              ),
              Expanded(
                child: vm.loading
                    ? const Center(child: CircularProgressIndicator())
                    : vm.items.isEmpty
                        ? const Center(child: Text('Không có khách hàng'))
                        : ListView.separated(
                            itemCount: vm.items.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, i) {
                              final c = vm.items[i];
                              return ListTile(
                                title: Text(c.name),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('ID: ${c.id}'),
                                    if (c.phone != null)
                                      Text('Phone: ${c.phone}'),
                                    if (c.dateString != null)
                                      Text('Ngày: ${c.dateString}'), // chỉ ngày
                                    if (c.sourceCustomer != null)
                                      Text('Nguồn: ${c.sourceCustomer}'),
                                    if (c.address != null)
                                      Text('Địa chỉ: ${c.address}'),
                                    if (c.healthNotes != null)
                                      Text('Ghi chú: ${c.healthNotes}'),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                        icon: const Icon(Icons.edit),
                                        onPressed: () => _edit(context, c)),
                                    IconButton(
                                        icon: const Icon(Icons.delete),
                                        onPressed: () => _delete(context, c)),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
              if (vm.error != null)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(vm.error!,
                      style: const TextStyle(color: Colors.red)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
