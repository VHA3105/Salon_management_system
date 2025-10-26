import 'package:flutter/material.dart';
import 'package:management/screens/catalog/models/service_model.dart';
import 'package:flutter/foundation.dart';

class ServiceProvider extends ChangeNotifier {
  final List<Service> _services = [];

  List<Service> get services => List.unmodifiable(_services);

  void addService(Service service) {
    _services.add(service);
    notifyListeners();
  }

  void updateService(Service updatedService) {
    final index = _services.indexWhere((s) => s.id == updatedService.id);
    if (index != -1) {
      _services[index] = updatedService;
      notifyListeners();
    }
  }

  void deleteService(String id) {
    _services.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}
