import 'package:flutter_test/flutter_test.dart';
import 'package:api_shopping_cart/main.dart';
import 'package:api_shopping_cart/models/product.dart';
import 'package:api_shopping_cart/services/product_service.dart';

class FakeService extends ProductService {
  @override
  Future<List<Product>> fetchProducts() async {
    return [
      const Product(
        id: 1,
        title: 'Smoke Test Backpack',
        price: 29.99,
        description: 'Smoke test description',
        category: 'electronics',
        image: 'https://example.com/smoke.jpg',
      ),
    ];
  }

  @override
  Future<List<String>> fetchCategories() async {
    return ['electronics'];
  }
}

void main() {
  testWidgets('App smoke test loads main widget', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(productService: FakeService()));
    await tester.pumpAndSettle();

    expect(find.byType(MyApp), findsOneWidget);
    expect(find.text('Smoke Test Backpack'), findsOneWidget);
  });
}
