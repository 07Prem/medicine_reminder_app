import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:api_shopping_cart/services/product_service.dart';

class MockHttpClient extends http.BaseClient {
  final http.Response Function(http.BaseRequest request) handler;

  MockHttpClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
    );
  }
}

void main() {
  group('ProductService Tests', () {
    test('fetchProducts returns list of Product on HTTP 200', () async {
      final mockClient = MockHttpClient((request) {
        if (request.url.toString() == 'https://fakestoreapi.com/products') {
          return http.Response(
            json.encode([
              {
                'id': 1,
                'title': 'Test Item',
                'price': 49.99,
                'description': 'Description',
                'category': 'electronics',
                'image': 'https://example.com/test.jpg',
              }
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      final service = ProductService(client: mockClient);
      final products = await service.fetchProducts();

      expect(products.length, 1);
      expect(products.first.id, 1);
      expect(products.first.title, 'Test Item');
      expect(products.first.price, 49.99);
    });

    test('fetchProducts throws Exception on non-200 HTTP response', () async {
      final mockClient = MockHttpClient((request) {
        return http.Response('Internal Server Error', 500);
      });

      final service = ProductService(client: mockClient);

      expect(() => service.fetchProducts(), throwsException);
    });

    test('fetchCategories returns string list on HTTP 200', () async {
      final mockClient = MockHttpClient((request) {
        if (request.url.toString() ==
            'https://fakestoreapi.com/products/categories') {
          return http.Response(
            json.encode(['electronics', 'jewelery', 'men\'s clothing']),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      final service = ProductService(client: mockClient);
      final categories = await service.fetchCategories();

      expect(categories, ['electronics', 'jewelery', 'men\'s clothing']);
    });

    test('fetchCategories throws Exception on non-200 status', () async {
      final mockClient = MockHttpClient((request) {
        return http.Response('Error', 404);
      });

      final service = ProductService(client: mockClient);

      expect(() => service.fetchCategories(), throwsException);
    });
  });
}
