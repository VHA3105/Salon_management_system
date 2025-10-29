import 'package:flutter/material.dart';
import 'package:management/screens/catalog/models/service_model.dart';
import 'package:management/screens/catalog/models/resource_model.dart';

class ServiceProvider extends ChangeNotifier {
  final List<Service> _services = [];

  List<Service> get services => List.unmodifiable(_services);

  // 🔹 Dữ liệu mẫu
  ServiceProvider() {
    _services.addAll([
      Service(
        serviceId: 1,
        serviceName: 'Gội đầu thư giãn',
        price: 100000,
        bufferTime: 10,
        resources: [
          Resource(id: 1, name: 'Ghế gội đầu', type: 'Thiết bị'),
          Resource(id: 2, name: 'Khăn sạch', type: 'Dụng cụ'),
        ],
      ),
      Service(
        serviceId: 1,
        serviceName: 'Gội đầu thư giãn',
        price: 100000,
        bufferTime: 10,
        resources: [
          Resource(id: 1, name: 'Ghế gội đầu', type: 'Thiết bị'),
          Resource(id: 2, name: 'Khăn sạch', type: 'Dụng cụ'),
        ],
      ),
    ]);
  }

  // 🔹 CREATE
  void addService(Service service) {
    final newId = _services.isNotEmpty ? _services.last.serviceId + 1 : 1;
    _services.add(
      service.copyWith(serviceId: newId),
    );
    notifyListeners();
  }

  // 🔹 READ (by ID)
  Service? getServiceById(int id) {
    return _services.firstWhere(
      (s) => s.serviceId == id,
      orElse: () => Service(
        serviceId: 0,
        serviceName: '',
        price: 0,
        bufferTime: 0,
        resources: [],
      ),
    );
  }

  // 🔹 UPDATE
  void updateService(Service updatedService) {
    final index =
        _services.indexWhere((s) => s.serviceId == updatedService.serviceId);
    if (index != -1) {
      _services[index] = updatedService;
      notifyListeners();
    }
  }

  // 🔹 DELETE
  void deleteService(int id) {
    _services.removeWhere((s) => s.serviceId == id);
    notifyListeners();
  }

  // 🔹 Gán resource
  void assignResource(int serviceId, Resource resource) {
    final index = _services.indexWhere((s) => s.serviceId == serviceId);
    if (index != -1) {
      final service = _services[index];
      final updatedResources = List<Resource>.from(service.resources)
        ..add(resource);
      _services[index] = service.copyWith(resources: updatedResources);
      notifyListeners();
    }
  }

  // 🔹 Xóa resource
  void removeResource(int serviceId, int resourceId) {
    final index = _services.indexWhere((s) => s.serviceId == serviceId);
    if (index != -1) {
      final service = _services[index];
      final updatedResources = List<Resource>.from(service.resources)
        ..removeWhere((r) => r.id == resourceId);
      _services[index] = service.copyWith(resources: updatedResources);
      notifyListeners();
    }
  }
}
