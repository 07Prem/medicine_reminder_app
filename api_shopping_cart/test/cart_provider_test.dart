import 'package:flutter_test/flutter_test.dart';
import 'package:api_shopping_cart/models/product.dart';
import 'package:api_shopping_cart/providers/cart_provider.dart';

void main() {
  group('CartProvider Tests', () {
    late CartProvider cart;

    const productA = Product(
      id: 1,
      title: 'Product A',
      price: 25.0,
      description: 'Test product A',
      category: 'electronics',
      image: 'https://example.com/a.jpg',
    );

    const productB = Product(
      id: 2,
      title: 'Product B',
      price: 15.5,
      description: 'Test product B',
      category: 'jewelery',
      image: 'https://example.com/b.jpg',
    );

    setUp(() {
      cart = CartProvider();
    });

    test('Initial cart state is empty with zero quantities and totals', () {
      expect(cart.isEmpty, isTrue);
      expect(cart.itemList.isEmpty, isTrue);
      expect(cart.totalQuantity, 0);
      expect(cart.distinctItemCount, 0);
      expect(cart.totalPrice, 0.0);
    });

    test('Adding product adds it with quantity 1 and notifies listeners', () {
      var notified = false;
      cart.addListener(() => notified = true);

      cart.addToCart(productA);

      expect(notified, isTrue);
      expect(cart.isEmpty, isFalse);
      expect(cart.distinctItemCount, 1);
      expect(cart.totalQuantity, 1);
      expect(cart.containsProduct(1), isTrue);
      expect(cart.getProductQuantity(1), 1);
      expect(cart.totalPrice, 25.0);
      expect(cart.itemList.first.subtotal, 25.0);
    });

    test('Adding the same product again increments its quantity', () {
      cart.addToCart(productA);
      cart.addToCart(productA);

      expect(cart.distinctItemCount, 1);
      expect(cart.totalQuantity, 2);
      expect(cart.getProductQuantity(1), 2);
      expect(cart.itemList.first.subtotal, 50.0);
      expect(cart.totalPrice, 50.0);
    });

    test('Adding multiple different products calculates total quantity and price correctly', () {
      cart.addToCart(productA); // 1 x $25 = $25
      cart.addToCart(productB); // 1 x $15.5 = $15.5
      cart.addToCart(productB); // 2 x $15.5 = $31.0

      expect(cart.distinctItemCount, 2);
      expect(cart.totalQuantity, 3);
      expect(cart.getProductQuantity(1), 1);
      expect(cart.getProductQuantity(2), 2);
      // Total price: 25.0 + 31.0 = 56.0
      expect(cart.totalPrice, 56.0);
    });

    test('increaseQuantity increases quantity of specified product', () {
      cart.addToCart(productA);
      cart.increaseQuantity(productA.id);

      expect(cart.getProductQuantity(productA.id), 2);
      expect(cart.totalPrice, 50.0);
    });

    test('decreaseQuantity decreases quantity when > 1', () {
      cart.addToCart(productA);
      cart.addToCart(productA); // qty = 2
      cart.decreaseQuantity(productA.id);

      expect(cart.getProductQuantity(productA.id), 1);
      expect(cart.totalPrice, 25.0);
    });

    test('decreaseQuantity removes product when quantity is 1', () {
      cart.addToCart(productA);
      cart.decreaseQuantity(productA.id);

      expect(cart.containsProduct(productA.id), isFalse);
      expect(cart.isEmpty, isTrue);
      expect(cart.totalQuantity, 0);
      expect(cart.totalPrice, 0.0);
    });

    test('removeFromCart completely removes product regardless of quantity', () {
      cart.addToCart(productA);
      cart.addToCart(productA);
      cart.addToCart(productB);

      cart.removeFromCart(productA.id);

      expect(cart.containsProduct(productA.id), isFalse);
      expect(cart.distinctItemCount, 1);
      expect(cart.totalQuantity, 1);
      expect(cart.totalPrice, 15.5);
    });

    test('clearCart removes all items and resets totals', () {
      cart.addToCart(productA);
      cart.addToCart(productB);

      cart.clearCart();

      expect(cart.isEmpty, isTrue);
      expect(cart.totalQuantity, 0);
      expect(cart.totalPrice, 0.0);
      expect(cart.distinctItemCount, 0);
    });
  });
}
