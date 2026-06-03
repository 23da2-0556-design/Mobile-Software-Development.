import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/database_service.dart';

class CartProvider with ChangeNotifier {
  List<CartItem> _items = [];
  final DatabaseService _db = DatabaseService();

  String? _userId;
  bool _isLoading = false;
  StreamSubscription<List<CartItem>>? _cartSubscription;

  List<CartItem> get items => _items;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  bool get isLoading => _isLoading;

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get shippingFee => subtotal > 0 ? 10.0 : 0.0;

  double get total => subtotal + shippingFee;

  // ─── Auth link ───────────────────────────────────────────────────────────

  /// Call this when the user signs in so the cart syncs to Firestore.
  Future<void> setUser(String? userId) async {
    if (_userId == userId) return;
    _userId = userId;
    
    // Cancel any previous stream
    await _cartSubscription?.cancel();
    _cartSubscription = null;

    if (userId != null) {
      _isLoading = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      // Migrate legacy cart field to subcollection if present
      await _db.migrateLegacyCart(userId);

      // We had items added locally while signed out, we should merge them
      if (_items.isNotEmpty) {
        final localItems = List<CartItem>.from(_items);
        _items.clear();
        for (var local in localItems) {
           await _db.addToCart(userId, local);
        }
      }

      // Start listening to the subcollection
      _cartSubscription = _db.getCartItems(userId).listen((firestoreItems) {
        _items = firestoreItems;
        _isLoading = false;
        notifyListeners();
      });
    } else {
      // User signed out, keep the in-memory items empty or as is
      _items.clear();
      SchedulerBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }

  @override
  void dispose() {
    _cartSubscription?.cancel();
    super.dispose();
  }

  // ─── Public API ──────────────────────────────────────────────────────────

  Future<void> addItem(Product product, String size, String color) async {
    CartItem? existingItem;
    for (var item in _items) {
      if (item.product.id == product.id &&
          item.selectedSize == size &&
          item.selectedColor == color) {
        existingItem = item;
        break;
      }
    }

    if (existingItem != null) {
      if (_userId != null && existingItem.id != null) {
        await _db.updateCartItemQuantity(_userId!, existingItem.id!, existingItem.quantity + 1);
      } else {
        existingItem.quantity++;
        notifyListeners();
      }
    } else {
      final newItem = CartItem(
        product: product,
        selectedSize: size,
        selectedColor: color,
        quantity: 1,
      );
      if (_userId != null) {
        await _db.addToCart(_userId!, newItem);
      } else {
        _items.add(newItem);
        notifyListeners();
      }
    }
  }

  Future<void> removeItem(int index) async {
    final item = _items[index];
    if (_userId != null && item.id != null) {
      await _db.removeCartItem(_userId!, item.id!);
    } else {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  Future<void> incrementQuantity(int index) async {
    final item = _items[index];
    if (_userId != null && item.id != null) {
      await _db.updateCartItemQuantity(_userId!, item.id!, item.quantity + 1);
    } else {
      item.quantity++;
      notifyListeners();
    }
  }

  Future<void> decrementQuantity(int index) async {
    final item = _items[index];
    if (item.quantity > 1) {
      if (_userId != null && item.id != null) {
        await _db.updateCartItemQuantity(_userId!, item.id!, item.quantity - 1);
      } else {
        item.quantity--;
        notifyListeners();
      }
    } else {
      await removeItem(index);
    }
  }

  Future<void> clear() async {
    if (_userId != null) {
      await _db.clearCart(_userId!);
    } else {
      _items.clear();
      notifyListeners();
    }
  }
}
