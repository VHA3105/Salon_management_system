import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductService {
  // Thay đổi IP 10.0.2.2 nếu chạy máy ảo, hoặc IP LAN nếu chạy máy thật
  static const String baseUrl = 'http://localhost:3000/api/products';

  // 1. Lấy danh sách sản phẩm
  Future<List<Product>> getProducts() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Product.fromJson(item)).toList();
    } else {
      throw Exception('Không thể tải danh sách sản phẩm');
    }
  }

  // 2. Tạo sản phẩm mới
  Future<Product> createProduct(Product product) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode == 201) {
      return Product.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Thêm sản phẩm thất bại: ${response.body}');
    }
  }

  // 3. Cập nhật sản phẩm
  Future<Product> updateProduct(int id, Product product) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode == 200) {
      return Product.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Cập nhật thất bại');
    }
  }

  // 4. Xóa sản phẩm
  Future<void> deleteProduct(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Xóa thất bại');
    }
  }
}
