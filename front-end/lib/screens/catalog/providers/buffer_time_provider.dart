import 'package:flutter/material.dart';
import '../models/buffer_time_model.dart';

class BufferTimeProvider extends ChangeNotifier {
  final List<BufferTime> _bufferTimes = [];

  List<BufferTime> get bufferTimes => List.unmodifiable(_bufferTimes);

  void loadSampleData() {
    if (_bufferTimes.isNotEmpty) return; // tránh load lại mỗi lần build
    _bufferTimes.addAll([
      BufferTime(id: '1', minutes: 10, note: 'Giữa hai dịch vụ ngắn'),
      BufferTime(id: '2', minutes: 20, note: 'Sau liệu trình dài'),
    ]);
    notifyListeners();
  }

  BufferTime? getById(String id) {
    try {
      return _bufferTimes.firstWhere((bt) => bt.id == id);
    } catch (_) {
      return null;
    }
  }

  void addBufferTime(BufferTime bufferTime) {
    _bufferTimes.add(bufferTime);
    notifyListeners();
  }

  void updateBufferTime(String id, BufferTime updated) {
    final index = _bufferTimes.indexWhere((bt) => bt.id == id);
    if (index != -1) {
      _bufferTimes[index] = updated;
      notifyListeners();
    }
  }

  void removeBufferTime(String id) {
    _bufferTimes.removeWhere((bt) => bt.id == id);
    notifyListeners();
  }
}
