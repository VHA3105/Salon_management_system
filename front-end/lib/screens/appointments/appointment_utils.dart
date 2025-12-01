import 'package:flutter/material.dart';

class AppointmentUtils {
  // ✅ CHUYỂN ĐỔI STATUS SANG TIẾNG VIỆT - FIX LẠI CHO ĐÚNG
  static String getStatusText(String status) {
    switch (status) {
      case 'pending':
      case 'chờ_xác_nhận':
        return 'Chờ xác nhận';
      case 'confirmed':
      case 'đã_xác_nhận':
        return 'Đã xác nhận';
      case 'in_progress':
      case 'đang_thực_hiện':
        return 'Đang thực hiện';
      case 'completed':
      case 'hoàn_thành':
        return 'Hoàn thành';
      case 'cancelled':
      case 'đã_hủy':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  // ✅ MÀU SẮC CHO TỪNG TRẠNG THÁI - FIX LẠI
  static Color getStatusColor(String status) {
    switch (status) {
      case 'pending':
      case 'chờ_xác_nhận':
        return Colors.orange;
      case 'confirmed':
      case 'đã_xác_nhận':
        return Colors.blue;
      case 'in_progress':
      case 'đang_thực_hiện':
        return Colors.purple;
      case 'completed':
      case 'hoàn_thành':
        return Colors.green;
      case 'cancelled':
      case 'đã_hủy':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ✅ MÀU NỀN NHẠT CHO BADGE - FIX LẠI
  static Color getStatusBackgroundColor(String status) {
    final color = getStatusColor(status);
    return color.withOpacity(0.1);
  }

  // ✅ ICON CHO TỪNG TRẠNG THÁI
  static IconData getStatusIcon(String status) {
    switch (status) {
      case 'pending':
      case 'chờ_xác_nhận':
        return Icons.pending;
      case 'confirmed':
      case 'đã_xác_nhận':
        return Icons.event_available;
      case 'in_progress':
      case 'đang_thực_hiện':
        return Icons.play_arrow;
      case 'completed':
      case 'hoàn_thành':
        return Icons.check_circle;
      case 'cancelled':
      case 'đã_hủy':
        return Icons.cancel;
      default:
        return Icons.event;
    }
  }

  // ✅ CHUYỂN ĐỔI TRẠNG THÁI TIẾNG ANH SANG TIẾNG VIỆT (để lưu trong database)
  static String convertToVietnameseStatus(String englishStatus) {
    switch (englishStatus) {
      case 'pending':
        return 'chờ_xác_nhận';
      case 'confirmed':
        return 'đã_xác_nhận';
      case 'in_progress':
        return 'đang_thực_hiện';
      case 'completed':
        return 'hoàn_thành';
      case 'cancelled':
        return 'đã_hủy';
      default:
        return englishStatus;
    }
  }

  // ✅ CHUYỂN ĐỔI TRẠNG THÁI TIẾNG VIỆT SANG TIẾNG ANH (nếu cần)
  static String convertToEnglishStatus(String vietnameseStatus) {
    switch (vietnameseStatus) {
      case 'chờ_xác_nhận':
        return 'pending';
      case 'đã_xác_nhận':
        return 'confirmed';
      case 'đang_thực_hiện':
        return 'in_progress';
      case 'hoàn_thành':
        return 'completed';
      case 'đã_hủy':
        return 'cancelled';
      default:
        return vietnameseStatus;
    }
  }
}
