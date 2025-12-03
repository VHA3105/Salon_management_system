import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'đã xác nhận':
        color = Colors.blue;
        text = 'Đã xác nhận';
        break;
      case 'checked_in':
      case 'đã check-in':
        color = AppTheme.spaAccent;
        text = 'Đã check-in';
        break;
      case 'in_progress':
      case 'đang thực hiện':
        color = Colors.purple;
        text = 'Đang thực hiện';
        break;
      case 'completed':
      case 'đã hoàn thành':
        color = Colors.green;
        text = 'Đã hoàn thành';
        break;
      case 'cancelled':
      case 'đã hủy':
        color = Colors.red;
        text = 'Đã hủy';
        break;
      case 'pending':
      case 'chờ xác nhận':
        color = Colors.grey;
        text = 'Chờ xác nhận';
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
