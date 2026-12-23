import 'package:flutter_test/flutter_test.dart';
import 'package:api_shopping_cart/models/product.dart';

void main() {
  group('Product Model Tests', () {
    test('fromJson parses standard product JSON correctly', () {
      final json = {
        'id': 1,
        'title': 'Test Backpack',
        'price': 109.95,
        'description': 'A great backpack for daily commute.',
        'category': 'men\'s clothing',
        'image': 'https://fakestoreapi.com/img/test.jpg',
      };

      final product = Product.fromJson(json);

      expect(product.id, 1);
      expect(product.title, 'Test Backpack');
      expect(product.price, 109.95);
      expect(product.description, 'A great backpack for daily commute.');
      expect(product.category, 'men\'s clothing');
      expect(product.image, 'https://fakestoreapi.com/img/test.jpg');
    });

    test('fromJson handles int price gracefully by converting to double', () {
      final json = {
        'id': 2,
        'title': 'T-Shirt',
        'price': 20,
        'description': 'Cotton tee',
        'category': 'clothing',
        'image': 'https://example.com/tee.jpg',
      };

      final product = Product.fromJson(json);

      expect(product.id, 2);
      expect(product.price, 20.0);
    });

    test('fromJson handles null values with fallback defaults', () {
      final json = <String, dynamic>{};

      final product = Product.fromJson(json);

      expect(product.id, 0);
      expect(product.title, '');
      expect(product.price, 0.0);
      expect(product.description, '');
      expect(product.category, '');
      expect(product.image, '');
    });

    test('toJson returns correct map', () {
      const product = Product(
        id: 5,
        title: 'Ring',
        price: 55.5,
        description: 'Gold ring',
        category: 'jewelery',
        image: 'https://example.com/ring.jpg',
      );

      final map = product.toJson();

      expect(map['id'], 5);
      expect(map['title'], 'Ring');
      expect(map['price'], 55.5);
      expect(map['category'], 'jewelery');
    });

    test('Equality and hashCode work on id', () {
      const p1 = Product(
        id: 1,
        title: 'Item 1',
        price: 10.0,
        description: 'Desc 1',
        category: 'Cat',
        image: 'img1',
      );
      const p2 = Product(
        id: 1,
        title: 'Item 1 Alt',
        price: 15.0,
        description: 'Desc 2',
        category: 'Cat',
        image: 'img2',
      );
      const p3 = Product(
        id: 2,
        title: 'Item 2',
        price: 10.0,
        description: 'Desc 1',
        category: 'Cat',
        image: 'img1',
      );

      expect(p1 == p2, isTrue);
      expect(p1 == p3, isFalse);
      expect(p1.hashCode, p2.hashCode);
    });
  });
}
