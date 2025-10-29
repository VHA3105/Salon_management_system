import 'package:flutter/foundation.dart';
import '../models/service_model.dart';
import '../models/resource_model.dart';

class ServiceProvider extends ChangeNotifier {
  final List<Service> _services = [
    Service(
      id: 1,
      name: 'Gội đầu dưỡng sinh',
      price: 150000,
      bufferTime: 10,
      resources: [
        Resource(
            id: 1,
            code: 'R001',
            name: 'Phòng Gội đầu 01',
            type: 'Phòng gội đầu'),
        Resource(
            id: 3, code: 'E001', name: 'Máy Xông hơi 01', type: 'Thiết bị'),
      ],
    ),
    Service(
      id: 2,
      name: 'Massage thư giãn',
      price: 250000,
      bufferTime: 15,
      resources: [
        Resource(
            id: 2,
            code: 'R002',
            name: 'Phòng Massage 01',
            type: 'Phòng massage'),
      ],
    ),
  ];

  List<Service> get services => List.unmodifiable(_services);

  void addService(Service s) {
    final newId = _services.isNotEmpty ? _services.last.id + 1 : 1;
    final newService = Service(
      id: newId,
      name: s.name,
      price: s.price,
      bufferTime: s.bufferTime,
      resources: s.resources,
    );
    _services.add(newService);
    notifyListeners();
  }

  void updateService(Service updated) {
    final index = _services.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      _services[index] = updated;
      notifyListeners();
    }
  }

  void deleteService(int id) {
    _services.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  Service? getById(int id) {
    try {
      return _services.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }
}
