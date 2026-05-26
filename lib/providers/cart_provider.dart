import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => {..._items};

  // Constructor
  CartProvider() {
    _loadCartFromPrefs();
  }

  // Get total number of item quantities in the cart
  int get itemCount {
    int total = 0;
    _items.forEach((key, cartItem) {
      total += cartItem.quantity;
    });
    return total;
  }

  // Get total price of all items in the cart
  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.product.price * cartItem.quantity;
    });
    return total;
  }

  // Add item or increment quantity
  Future<void> addItem(Product product) async {
    if (_items.containsKey(product.id)) {
      // Change quantity
      _items.update(
        product.id,
        (existingCartItem) => CartItem(
          product: existingCartItem.product,
          quantity: existingCartItem.quantity + 1,
        ),
      );
    } else {
      // Add new item
      _items.putIfAbsent(
        product.id,
        () => CartItem(product: product, quantity: 1),
      );
    }
    notifyListeners();
    await _saveCartToPrefs();
  }

  // Decrement item quantity or remove if it becomes 0
  Future<void> decrementItem(String productId) async {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          product: existingCartItem.product,
          quantity: existingCartItem.quantity - 1,
        ),
      );
    } else {
      _items.remove(productId);
    }
    notifyListeners();
    await _saveCartToPrefs();
  }

  // Remove item completely from the cart
  Future<void> removeItem(String productId) async {
    _items.remove(productId);
    notifyListeners();
    await _saveCartToPrefs();
  }

  // Clear all items in the cart
  Future<void> clearCart() async {
    _items.clear();
    notifyListeners();
    await _saveCartToPrefs();
  }

  // Save cart to SharedPreferences
  Future<void> _saveCartToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String cartData = json.encode(
        _items.map((key, value) => MapEntry(key, value.toJson())),
      );
      await prefs.setString('cart_items', cartData);
    } catch (e) {
      debugPrint('Error saving cart data: $e');
    }
  }

  // Load cart from SharedPreferences
  Future<void> _loadCartFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? cartData = prefs.getString('cart_items');
      if (cartData != null) {
        final Map<String, dynamic> decoded = json.decode(cartData) as Map<String, dynamic>;
        _items.clear();
        decoded.forEach((key, value) {
          _items[key] = CartItem.fromJson(value as Map<String, dynamic>);
        });
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading cart data: $e');
    }
  }
}
