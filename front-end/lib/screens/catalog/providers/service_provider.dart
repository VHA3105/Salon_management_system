import 'package:flutter/foundation.dart';
import '../models/service_model.dart';

class ServiceProvider extends ChangeNotifier {
  final List<Service> _services = [
    Service(
      id: '1',
      name: 'Giặt ủi',
      description: 'Dịch vụ giặt ủi cao cấp',
      price: 50000,
    ),
    Service(
      id: '2',
      name: 'Dọn phòng',
      description: 'Dọn phòng hàng ngày',
      price: 100000,
    ),
  ];

  List<Service> get services => _services;

  void add(Service service) {
    _services.add(service);
    notifyListeners();
  }

  void update(Service service) {
    final index = _services.indexWhere((s) => s.id == service.id);
    if (index != -1) {
      _services[index] = service;
      notifyListeners();
    }
  }

  void delete(String id) {
    _services.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}
