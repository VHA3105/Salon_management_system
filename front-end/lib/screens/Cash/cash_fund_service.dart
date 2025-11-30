import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:management/screens/Cash/cash_fund_model.dart';

class CashDrawerService {
  static const String baseUrl =
      "https://salon-management-system-q35s.onrender.com/api";

  Future<CashDrawer> getCurrentShift(int userId) async {
    final url = Uri.parse("$baseUrl/cash-drawers/current?userId=$userId");
    final res = await http.get(url);
    final data = jsonDecode(res.body);
    return CashDrawer.fromJson(data);
  }

  Future<bool> openShift(int userId, double firstShift) async {
    final url = Uri.parse("$baseUrl/cash-drawers/open?userId=$userId");
    final res = await http.post(url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"firstShift": firstShift}));
    return res.statusCode == 200 || res.statusCode == 201;
  }

  Future<bool> closeShift(int userId, double lastReal) async {
    final url = Uri.parse("$baseUrl/cash-drawers/close?userId=$userId");
    final res = await http.post(url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"lastReal": lastReal}));
    return res.statusCode == 200 || res.statusCode == 201;
  }
}
