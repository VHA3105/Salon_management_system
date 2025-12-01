class ResourceBrief {
  final int id;
  final String name;
  final String? type;
  ResourceBrief({required this.id, required this.name, this.type});
  factory ResourceBrief.fromMap(Map<String, dynamic> m) => ResourceBrief(
      id: m['id'] as int,
      name: m['name'] as String,
      type: m['type'] as String?);
}

class ServiceModel {
  final int id;
  final String name;
  final num price;
  final num bufferTime;
  final List<ResourceBrief> resources;
  ServiceModel({
    required this.id,
    required this.name,
    required this.price,
    required this.bufferTime,
    this.resources = const [],
  });

  List<int> get resourceIds => resources.map((e) => e.id).toList();

  factory ServiceModel.fromMap(Map<String, dynamic> m) {
    final List<ResourceBrief> res = (m['serviceResources'] as List<dynamic>?)
            ?.map((e) =>
                ResourceBrief.fromMap(e['resource'] as Map<String, dynamic>))
            .toList() ??
        const [];
    return ServiceModel(
      id: m['id'] as int,
      name: m['name'] as String,
      price: (m['price'] is String) ? num.parse(m['price']) : m['price'] as num,
      bufferTime: (m['bufferTime'] is String)
          ? num.parse(m['bufferTime'])
          : m['bufferTime'] as num,
      resources: res,
    );
  }
}

class CreateServiceDto {
  final String name;
  final num price;
  final num bufferTime;
  final List<int>? resourceIds;
  CreateServiceDto({
    required this.name,
    required this.price,
    required this.bufferTime,
    this.resourceIds,
  });
  Map<String, dynamic> toMap() => {
        'name': name,
        'price': price,
        'bufferTime': bufferTime,
        if (resourceIds != null) 'resourceIds': resourceIds,
      };
}

class UpdateServiceDto {
  final String? name;
  final num? price;
  final num? bufferTime;
  final List<int>? resourceIds;
  UpdateServiceDto({this.name, this.price, this.bufferTime, this.resourceIds});
  Map<String, dynamic> toMap() => {
        if (name != null) 'name': name,
        if (price != null) 'price': price,
        if (bufferTime != null) 'bufferTime': bufferTime,
        if (resourceIds != null) 'resourceIds': resourceIds,
      };
}
