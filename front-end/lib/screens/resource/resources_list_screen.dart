// lib/screens/catalog/views/resource/resources_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/resource/models/resource_model.dart';
import 'package:management/screens/resource/resource_provider.dart';

class ResourcesListScreen extends StatefulWidget {
  const ResourcesListScreen({Key? key}) : super(key: key);

  @override
  State<ResourcesListScreen> createState() => _ResourcesListScreenState();
}

class _ResourcesListScreenState extends State<ResourcesListScreen> {
  String _searchKeyword = '';

  // 🔹 Icon tương ứng cho từng loại phòng
  IconData _getRoomIcon(String type) {
    if (type.toLowerCase().contains('gội')) return Icons.wash;
    if (type.toLowerCase().contains('massage')) return Icons.spa;
    if (type.toLowerCase().contains('da')) return Icons.face;
    if (type.toLowerCase().contains('xông')) return Icons.thermostat;
    if (type.toLowerCase().contains('vip')) return Icons.king_bed;
    return Icons.meeting_room;
  }

  // 🔹 Màu sắc tương ứng cho từng loại phòng
  Color _getRoomColor(String type) {
    if (type.toLowerCase().contains('gội')) return const Color(0xFF4FC3F7);
    if (type.toLowerCase().contains('massage')) return const Color(0xFFBA68C8);
    if (type.toLowerCase().contains('da')) return const Color(0xFF4DB6AC);
    if (type.toLowerCase().contains('xông')) return const Color(0xFFFFB74D);
    if (type.toLowerCase().contains('vip')) return const Color(0xFFF06292);
    return const Color(0xFF7986CB);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ResourceProvider>(context);

    final rooms = provider.resources
        .where((r) => r.type.toLowerCase().contains('phòng'))
        .where(
            (r) => r.name.toLowerCase().contains(_searchKeyword.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F4),
      appBar: AppBar(
        title: const Text(
          'Danh sách phòng',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF6D5D6E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // 🔹 Ô tìm kiếm được thiết kế lại
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search, color: Color(0xFF6D5D6E)),
                hintText: 'Tìm kiếm phòng...',
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              onChanged: (value) => setState(() => _searchKeyword = value),
            ),
          ),

          // 🔹 Thống kê nhanh - ĐÃ SỬA
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6D5D6E), Color(0xFF4F4A59)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(rooms.length, 'Tổng số phòng'),
                  _buildStatItem(rooms.length, 'Phòng hiện có'), // ✅ ĐÃ SỬA
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Danh sách phòng được thiết kế lại
          Expanded(
            child: rooms.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      return _buildRoomCard(room, context, provider);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/catalog-room-detail'),
        backgroundColor: const Color(0xFF6D5D6E),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildStatItem(int count, String label) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.meeting_room_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có phòng nào',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Nhấn nút + để thêm phòng mới',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(
      Resource room, BuildContext context, ResourceProvider provider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: ListTile(
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _getRoomColor(room.type).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getRoomIcon(room.type),
              color: _getRoomColor(room.type),
              size: 24,
            ),
          ),
          title: Text(
            room.name,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                room.type,
                style: TextStyle(
                  color: _getRoomColor(room.type),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Mã: ${room.code}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          trailing: Container(
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: () => _showDeleteDialog(room, provider),
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          onTap: () {
            Navigator.pushNamed(
              context,
              '/catalog-room-detail',
              arguments: room.id,
            );
          },
        ),
      ),
    );
  }

  void _showDeleteDialog(Resource room, ResourceProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa phòng "${room.name}"?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteResource(room.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã xóa phòng "${room.name}"'),
                  backgroundColor: const Color(0xFF6D5D6E),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
