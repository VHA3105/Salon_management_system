import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/providers/buffer_time_provider.dart';
import 'package:management/utils/app_navigator.dart';

class BufferTimeListScreen extends StatelessWidget {
  const BufferTimeListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BufferTimeProvider>(context);
    provider.loadSampleData();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buffer Time'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => AppNavigator.toCatalogBufferTimeDetail(context),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: provider.bufferTimes.length,
        itemBuilder: (context, index) {
          final bt = provider.bufferTimes[index];
          return ListTile(
            title: Text('${bt.minutes} phút'),
            subtitle: Text(bt.note ?? ''),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Xác nhận xóa'),
                    content: Text('Bạn có chắc muốn xóa "${bt.minutes} phút"?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Xóa'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) provider.removeBufferTime(bt.id);
              },
            ),
            onTap: () => AppNavigator.toCatalogBufferTimeDetail(
              context,
              bufferTimeId: bt.id,
            ),
          );
        },
      ),
    );
  }
}
