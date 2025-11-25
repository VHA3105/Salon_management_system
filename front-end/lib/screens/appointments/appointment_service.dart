import 'dart:convert';
import 'package:http/http.dart' as http;
import 'appointment_model.dart';

class AppointmentService {
static const String baseUrl = "[http://localhost:3000/appointments](http://localhost:3000/appointments)";

Future<List<Appointment>> getAll() async {
final res = await http.get(Uri.parse(baseUrl));

```
if (res.statusCode != 200) throw Exception("Failed to load appointments");

List data = jsonDecode(res.body);
return data.map((e) => Appointment.fromJson(e)).toList();
```

}

Future<Appointment> getById(int id) async {
final res = await http.get(Uri.parse("$baseUrl/$id"));

```
if (res.statusCode != 200) throw Exception("Failed to load appointment");

return Appointment.fromJson(jsonDecode(res.body));
```

}

Future<bool> createAppointment(Map<String, dynamic> body) async {
final res = await http.post(
Uri.parse(baseUrl),
headers: {"Content-Type": "application/json"},
body: jsonEncode(body),
);

```
return res.statusCode == 201;
```

}

Future<bool> confirm(int id) async {
final res = await http.patch(Uri.parse("$baseUrl/$id/confirm"));
return res.statusCode == 200;
}

Future<bool> checkin(int id, String time) async {
final res = await http.patch(
Uri.parse("$baseUrl/$id/checkin"),
headers: {"Content-Type": "application/json"},
body: jsonEncode({"checkInTime": time}),
);

```
return res.statusCode == 200;
```

}

Future<bool> checkout(int id, String time) async {
final res = await http.patch(
Uri.parse("$baseUrl/$id/checkout"),
headers: {"Content-Type": "application/json"},
body: jsonEncode({"checkOutTime": time}),
);

```
return res.statusCode == 200;
```

}

Future<bool> cancel(int id) async {
final res = await http.patch(Uri.parse("$baseUrl/$id/cancel"));
return res.statusCode == 200;
}
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'appointment_model.dart';

class AppointmentService {
static const String baseUrl = "[http://localhost:3000/appointments](http://localhost:3000/appointments)";

Future<List<Appointment>> getAll() async {
final res = await http.get(Uri.parse(baseUrl));

```
if (res.statusCode != 200) throw Exception("Failed to load appointments");

List data = jsonDecode(res.body);
return data.map((e) => Appointment.fromJson(e)).toList();
```

}

Future<Appointment> getById(int id) async {
final res = await http.get(Uri.parse("$baseUrl/$id"));

```
if (res.statusCode != 200) throw Exception("Failed to load appointment");

return Appointment.fromJson(jsonDecode(res.body));
```

}

Future<bool> createAppointment(Map<String, dynamic> body) async {
final res = await http.post(
Uri.parse(baseUrl),
headers: {"Content-Type": "application/json"},
body: jsonEncode(body),
);

```
return res.statusCode == 201;
```

}

Future<bool> confirm(int id) async {
final res = await http.patch(Uri.parse("$baseUrl/$id/confirm"));
return res.statusCode == 200;
}

Future<bool> checkin(int id, String time) async {
final res = await http.patch(
Uri.parse("$baseUrl/$id/checkin"),
headers: {"Content-Type": "application/json"},
body: jsonEncode({"checkInTime": time}),
);

```
return res.statusCode == 200;
```

}

Future<bool> checkout(int id, String time) async {
final res = await http.patch(
Uri.parse("$baseUrl/$id/checkout"),
headers: {"Content-Type": "application/json"},
body: jsonEncode({"checkOutTime": time}),
);

```
return res.statusCode == 200;
```

}

Future<bool> cancel(int id) async {
final res = await http.patch(Uri.parse("$baseUrl/$id/cancel"));
return res.statusCode == 200;
}
}
