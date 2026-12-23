import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductService {
  static const String baseUrl = 'https://fakestoreapi.com';

  final http.Client _client;

  ProductService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches all products from the FakeStore API.
  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _client.get(Uri.parse('$baseUrl/products'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList =
            json.decode(response.body) as List<dynamic>;
        return jsonList
            .map((item) => Product.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
            'Failed to load products: HTTP ${response.statusCode}');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to load products: $e');
    }
  }

  /// Fetches available product categories from the FakeStore API.
  Future<List<String>> fetchCategories() async {
    try {
      final response =
          await _client.get(Uri.parse('$baseUrl/products/categories'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList =
            json.decode(response.body) as List<dynamic>;
        return jsonList.map((item) => item.toString()).toList();
      } else {
        throw Exception(
            'Failed to load categories: HTTP ${response.statusCode}');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to load categories: $e');
    }
  }
}
