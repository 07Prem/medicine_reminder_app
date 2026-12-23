import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  /// Subtotal for this specific product (unit price * quantity).
  double get subtotal => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  /// Read-only map of items keyed by product ID.
  Map<int, CartItem> get items => Map.unmodifiable(_items);

  /// List of cart items for ListView display.
  List<CartItem> get itemList => _items.values.toList();

  /// Total quantity of all items in cart.
  int get totalQuantity {
    return _items.values.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  /// Total count of distinct products in cart.
  int get distinctItemCount => _items.length;

  /// Grand total price of all items in cart.
  double get totalPrice {
    return _items.values.fold<double>(0.0, (sum, item) => sum + item.subtotal);
  }

  /// Whether the cart is currently empty.
  bool get isEmpty => _items.isEmpty;

  /// Check if a product is already in the cart.
  bool containsProduct(int productId) => _items.containsKey(productId);

  /// Get the quantity of a specific product currently in the cart.
  int getProductQuantity(int productId) => _items[productId]?.quantity ?? 0;

  /// Adds a product to the cart, incrementing quantity if already added.
  void addToCart(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += 1;
    } else {
      _items[product.id] = CartItem(product: product, quantity: 1);
    }
    notifyListeners();
  }

  /// Increases quantity of an existing item.
  void increaseQuantity(int productId) {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity += 1;
      notifyListeners();
    }
  }

  /// Decreases quantity of an item; if quantity reaches 0, removes the item.
  void decreaseQuantity(int productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity -= 1;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  /// Removes a product entirely from the cart.
  void removeFromCart(int productId) {
    if (_items.containsKey(productId)) {
      _items.remove(productId);
      notifyListeners();
    }
  }

  /// Clears all items from the cart.
  void clearCart() {
    if (_items.isNotEmpty) {
      _items.clear();
      notifyListeners();
    }
  }
}
