import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import '../models/order_model.dart';

class ShopApiService {
  static const String _baseUrl =
      'https://69352ca8fa8e704dafbd0dd2.mockapi.io/api/v1';

  // =======================
  // PRODUK
  // =======================

  Future<List<Product>> getProducts() async {
    final uri = Uri.parse('$_baseUrl/products');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil produk (${response.statusCode})');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Fungsi pencarian produk berdasarkan query
  Future<List<Product>> searchProducts(String query) async {
    final uri = Uri.parse(
      '$_baseUrl/products?name=$query',
    ); // Contoh API dengan parameter pencarian
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil produk pencarian');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Product> getProductById(String id) async {
    final uri = Uri.parse('$_baseUrl/products/$id');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil detail produk');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Product.fromJson(data);
  }

  // =======================
  // PESANAN (nanti dipakai checkout)
  // =======================

  Future<List<Order>> getOrders() async {
    final uri = Uri.parse('$_baseUrl/orders');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil pesanan');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Order> createOrder(Order order) async {
    final uri = Uri.parse('$_baseUrl/orders');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(order.toJson()),
    );

    if (response.statusCode != 201) {
      throw Exception('Gagal membuat pesanan');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Order.fromJson(data);
  }
}
