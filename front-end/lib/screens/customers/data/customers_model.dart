class CustomerModel {
  final int id;
  final String name;
  final String? phone;
  final DateTime? date; // parse từ string ISO của BE
  final String? sourceCustomer;
  final String? address;
  final String? healthNotes;

  CustomerModel({
    required this.id,
    required this.name,
    this.phone,
    this.date,
    this.sourceCustomer,
    this.address,
    this.healthNotes,
  });

  String? get dateString {
    final d = date;
    if (d == null) return null;
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static bool _isNullLike(dynamic v) {
    if (v == null) return true;
    if (v is String) {
      final t = v.trim();
      return t.isEmpty ||
          t.toLowerCase() == 'null' ||
          t.toUpperCase() == 'NULL';
    }
    return false;
  }

  static String? _str(dynamic v) => _isNullLike(v) ? null : v.toString();

  static DateTime? _dt(dynamic v) {
    final s = _str(v);
    if (s == null) return null;
    try {
      return DateTime.parse(s);
    } catch (_) {
      return null;
    }
  }

  factory CustomerModel.fromMap(Map<String, dynamic> m) {
    final rawId = m['id'];
    final id =
        (rawId is int) ? rawId : int.tryParse(rawId?.toString() ?? '0') ?? 0;
    return CustomerModel(
      id: id,
      name: _str(m['name']) ?? 'N/A',
      phone: _str(m['phone']),
      date: _dt(m['date']), // BE trả "2025-11-29T03:41:09.000Z" -> parse OK
      sourceCustomer: _str(m['sourceCustomer']),
      address: _str(m['address']),
      healthNotes: _str(m['healthNotes']),
    );
  }
}

// DTO: dùng String? cho date, gửi ISO-8601 đầy đủ
class CreateCustomerDto {
  final String name;
  final String phone;
  final String? date; // ISO: YYYY-MM-DDT00:00:00.000Z
  final String? sourceCustomer;
  final String? address;
  final String? healthNotes;

  CreateCustomerDto({
    required this.name,
    required this.phone,
    this.date,
    this.sourceCustomer,
    this.address,
    this.healthNotes,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        if (date != null && date!.trim().isNotEmpty) 'date': date,
        if (sourceCustomer != null && sourceCustomer!.trim().isNotEmpty)
          'sourceCustomer': sourceCustomer,
        if (address != null && address!.trim().isNotEmpty) 'address': address,
        if (healthNotes != null && healthNotes!.trim().isNotEmpty)
          'healthNotes': healthNotes,
      };
}

class UpdateCustomerDto {
  final String? name;
  final String? phone;
  final String? date; // ISO: YYYY-MM-DDT00:00:00.000Z
  final String? sourceCustomer;
  final String? address;
  final String? healthNotes;

  UpdateCustomerDto({
    this.name,
    this.phone,
    this.date,
    this.sourceCustomer,
    this.address,
    this.healthNotes,
  });

  Map<String, dynamic> toMap() => {
        if (name != null && name!.trim().isNotEmpty) 'name': name,
        if (phone != null && phone!.trim().isNotEmpty) 'phone': phone,
        if (date != null && date!.trim().isNotEmpty) 'date': date,
        if (sourceCustomer != null && sourceCustomer!.trim().isNotEmpty)
          'sourceCustomer': sourceCustomer,
        if (address != null && address!.trim().isNotEmpty) 'address': address,
        if (healthNotes != null && healthNotes!.trim().isNotEmpty)
          'healthNotes': healthNotes,
      };
}
