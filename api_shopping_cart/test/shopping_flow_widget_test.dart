import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:api_shopping_cart/models/product.dart';
import 'package:api_shopping_cart/providers/cart_provider.dart';
import 'package:api_shopping_cart/screens/product_screen.dart';
import 'package:api_shopping_cart/services/product_service.dart';

class MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

class FakeProductService extends ProductService {
  List<Product> productsToReturn;
  List<String> categoriesToReturn;
  bool shouldThrow;

  FakeProductService({
    required this.productsToReturn,
    required this.categoriesToReturn,
    this.shouldThrow = false,
  });

  @override
  Future<List<Product>> fetchProducts() async {
    if (shouldThrow) {
      throw Exception('Simulated network error');
    }
    return productsToReturn;
  }

  @override
  Future<List<String>> fetchCategories() async {
    if (shouldThrow) {
      throw Exception('Simulated category error');
    }
    return categoriesToReturn;
  }
}

Widget createTestApp({
  required FakeProductService service,
  CartProvider? cartProvider,
}) {
  return ChangeNotifierProvider<CartProvider>(
    create: (_) => cartProvider ?? CartProvider(),
    child: MaterialApp(
      home: ProductScreen(productService: service),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = MockHttpOverrides();
  });

  final sampleProducts = [
    const Product(
      id: 1,
      title: 'Fjallraven Backpack',
      price: 100.0,
      description: 'Durable backpack',
      category: 'men\'s clothing',
      image: 'https://example.com/bag.jpg',
    ),
    const Product(
      id: 2,
      title: 'Diamond Ring',
      price: 250.0,
      description: 'Shiny ring',
      category: 'jewelery',
      image: 'https://example.com/ring.jpg',
    ),
    const Product(
      id: 3,
      title: 'Smart LED TV',
      price: 400.0,
      description: '4K Ultra HD',
      category: 'electronics',
      image: 'https://example.com/tv.jpg',
    ),
  ];

  final sampleCategories = ['men\'s clothing', 'jewelery', 'electronics'];

  group('ProductScreen Widget Tests', () {
    testWidgets('Displays products in GridView after loading',
        (WidgetTester tester) async {
      final service = FakeProductService(
        productsToReturn: sampleProducts,
        categoriesToReturn: sampleCategories,
      );

      await tester.pumpWidget(createTestApp(service: service));

      // Wait for async load to finish
      await tester.pumpAndSettle();

      // Check product titles exist
      expect(find.text('Fjallraven Backpack'), findsOneWidget);
      expect(find.text('Diamond Ring'), findsOneWidget);
      expect(find.text('Smart LED TV'), findsOneWidget);

      // Check prices formatted
      expect(find.text('\$100.00'), findsOneWidget);
      expect(find.text('\$250.00'), findsOneWidget);
      expect(find.text('\$400.00'), findsOneWidget);

      // Check categories displayed
      expect(find.text('MEN\'S CLOTHING'), findsOneWidget);
      expect(find.text('JEWELERY'), findsOneWidget);
      expect(find.text('ELECTRONICS'), findsOneWidget);

      // Check Add to Cart buttons exist
      expect(find.text('Add to Cart'), findsNWidgets(3));
    });

    testWidgets('Displays error message and allows Retry',
        (WidgetTester tester) async {
      final service = FakeProductService(
        productsToReturn: sampleProducts,
        categoriesToReturn: sampleCategories,
        shouldThrow: true,
      );

      await tester.pumpWidget(createTestApp(service: service));
      await tester.pumpAndSettle();

      // Error message should be visible
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Simulated network error'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);

      // Fix service and tap Retry
      service.shouldThrow = false;
      await tester.tap(find.widgetWithText(ElevatedButton, 'Retry'));
      await tester.pumpAndSettle();

      // Products should now be visible
      expect(find.text('Fjallraven Backpack'), findsOneWidget);
    });

    testWidgets('Displays message when no products are available',
        (WidgetTester tester) async {
      final service = FakeProductService(
        productsToReturn: [],
        categoriesToReturn: [],
      );

      await tester.pumpWidget(createTestApp(service: service));
      await tester.pumpAndSettle();

      expect(find.text('No products are available.'), findsOneWidget);
    });

    testWidgets('Search filters products case-insensitively',
        (WidgetTester tester) async {
      final service = FakeProductService(
        productsToReturn: sampleProducts,
        categoriesToReturn: sampleCategories,
      );

      await tester.pumpWidget(createTestApp(service: service));
      await tester.pumpAndSettle();

      // Type lowercase search term 'ring'
      await tester.enterText(
          find.byType(TextField), 'ring');
      await tester.pumpAndSettle();

      // Diamond Ring should be visible, others should not
      expect(find.text('Diamond Ring'), findsOneWidget);
      expect(find.text('Fjallraven Backpack'), findsNothing);
      expect(find.text('Smart LED TV'), findsNothing);

      // Clear search
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      expect(find.text('Fjallraven Backpack'), findsOneWidget);
      expect(find.text('Diamond Ring'), findsOneWidget);
      expect(find.text('Smart LED TV'), findsOneWidget);
    });

    testWidgets('Category dropdown filters products and works with search',
        (WidgetTester tester) async {
      final service = FakeProductService(
        productsToReturn: sampleProducts,
        categoriesToReturn: sampleCategories,
      );

      await tester.pumpWidget(createTestApp(service: service));
      await tester.pumpAndSettle();

      // Select 'jewelery' from dropdown
      await tester.tap(find.text('All Categories'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Jewelery').last);
      await tester.pumpAndSettle();

      // Only jewelery should be visible
      expect(find.text('Diamond Ring'), findsOneWidget);
      expect(find.text('Fjallraven Backpack'), findsNothing);
      expect(find.text('Smart LED TV'), findsNothing);

      // Now add search term that doesn't match jewelery
      await tester.enterText(find.byType(TextField), 'backpack');
      await tester.pumpAndSettle();

      expect(
          find.text('No products match your search or filter.'), findsOneWidget);

      // Reset filters button should reset both search and category
      await tester.tap(find.widgetWithText(OutlinedButton, 'Reset Filters'));
      await tester.pumpAndSettle();

      expect(find.text('Fjallraven Backpack'), findsOneWidget);
      expect(find.text('Diamond Ring'), findsOneWidget);
    });
  });

  group('Cart Flow and Shared State Tests', () {
    testWidgets('Add to cart updates badge and shared cart state across screens',
        (WidgetTester tester) async {
      final service = FakeProductService(
        productsToReturn: sampleProducts,
        categoriesToReturn: sampleCategories,
      );
      final cart = CartProvider();

      await tester.pumpWidget(
        createTestApp(service: service, cartProvider: cart),
      );
      await tester.pumpAndSettle();

      // Initially cart badge is 0 (not visible)
      expect(cart.totalQuantity, 0);

      // Tap Add to Cart on first product ('Fjallraven Backpack', $100)
      final addButtons = find.widgetWithText(ElevatedButton, 'Add to Cart');
      await tester.tap(addButtons.first);
      await tester.pumpAndSettle();

      // In-cart indicator on card shows 'In cart: 1'
      expect(find.text('In cart: 1'), findsOneWidget);
      expect(cart.totalQuantity, 1);
      expect(find.text('1'), findsWidgets); // badge contains '1'

      // Tap Add to Cart again
      await tester.tap(addButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('In cart: 2'), findsOneWidget);
      expect(cart.totalQuantity, 2);

      // Tap cart icon in AppBar to navigate to CartScreen
      await tester.tap(find.byIcon(Icons.shopping_cart));
      await tester.pumpAndSettle();

      // We should now be on Shopping Cart screen
      expect(find.text('Shopping Cart'), findsOneWidget);
      expect(find.text('Fjallraven Backpack'), findsOneWidget);
      expect(find.text('Price: \$100.00'), findsOneWidget);
      expect(find.text('Subtotal: \$200.00'), findsOneWidget);
      expect(find.text('Total Quantity:'), findsOneWidget);
      expect(find.text('2 items'), findsOneWidget);
      expect(find.text('\$200.00'), findsWidgets);

      // Increase quantity with '+' button
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();

      expect(find.text('3'), findsOneWidget);
      expect(find.text('Subtotal: \$300.00'), findsOneWidget);
      expect(find.text('3 items'), findsOneWidget);
      expect(cart.totalQuantity, 3);
      expect(cart.totalPrice, 300.0);

      // Decrease quantity with '-' button
      await tester.tap(find.byIcon(Icons.remove_circle_outline));
      await tester.pumpAndSettle();

      expect(find.text('2'), findsOneWidget);
      expect(find.text('Subtotal: \$200.00'), findsOneWidget);
      expect(find.text('2 items'), findsOneWidget);

      // Remove product with delete icon
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Cart should now be empty
      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(find.text('Browse Products'), findsOneWidget);

      // Tap Browse Products to return
      await tester.tap(find.widgetWithText(ElevatedButton, 'Browse Products'));
      await tester.pumpAndSettle();

      // Back on Products screen
      expect(find.text('Products'), findsOneWidget);
      expect(cart.totalQuantity, 0);
    });
  });
}
