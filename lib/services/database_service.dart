import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user_profile.dart';
import '../models/payment_card.dart';
import '../models/shipping_address.dart';
import '../data/sample_products.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Products ────────────────────────────────────────────────────────────────

  /// Only uploads if the collection is empty (safe to call on every startup).
  Future<void> uploadSampleProductsIfEmpty() async {
    try {
      final snapshot = await _db.collection('products').limit(1).get();
      if (snapshot.docs.isNotEmpty) return; // already seeded

      final batch = _db.batch();
      final col = _db.collection('products');
      for (var product in sampleProducts) {
        batch.set(col.doc(product.id), product.toMap());
      }
      await batch.commit();
      debugPrint('Sample products seeded to Firestore.');
    } catch (e) {
      debugPrint('Error seeding products: $e');
    }
  }

  /// Stream of all products.
  Stream<List<Product>> getProducts() {
    return _db.collection('products').snapshots().map((snap) =>
        snap.docs.map((doc) => Product.fromMap(doc.data())).toList());
  }

  /// Stream of products filtered by category.
  Stream<List<Product>> getProductsByCategory(String category) {
    if (category == 'All') return getProducts();
    return _db
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => Product.fromMap(doc.data())).toList());
  }

  // ─── User Profile ─────────────────────────────────────────────────────────

  /// Live stream of a user's profile document.
  Stream<UserProfile?> getUserProfile(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((snap) {
      if (snap.exists && snap.data() != null) {
        return UserProfile.fromMap(snap.data()!, snap.id);
      }
      return null;
    });
  }

  /// Merge-update a user's profile doc.
  Future<void> updateUserProfile(UserProfile profile) async {
    await _db
        .collection('users')
        .doc(profile.id)
        .set(profile.toMap(), SetOptions(merge: true));
  }

  Future<String> uploadProfileImage(String userId, XFile imageFile) async {
    // Read the image bytes and encode to base64
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);
    final mimeType = imageFile.mimeType ?? 'image/jpeg';
    
    // Return a data URI string which will be saved in Firestore
    return 'data:$mimeType;base64,$base64Image';
  }

  /// Toggles a connection status for other payment methods (like PayPal, Apple Pay) in the user profile
  Future<void> toggleOtherPaymentMethod(String userId, String method, bool isConnected) async {
    await _db.collection('users').doc(userId).set({
      'connectedMethods': { method: isConnected }
    }, SetOptions(merge: true));
  }

  /// Live stream of connected external payment methods
  Stream<Map<String, bool>> getConnectedMethods(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return {};
      final data = snap.data()!['connectedMethods'] as Map<String, dynamic>? ?? {};
      return data.map((key, value) => MapEntry(key, value as bool));
    });
  }

  // ─── Payment Cards ────────────────────────────────────────────────────────

  /// Stream of saved payment cards for a user
  Stream<List<PaymentCard>> getPaymentCards(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('paymentCards')
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => PaymentCard.fromMap(doc.data(), doc.id)).toList());
  }

  /// Add a new payment card
  Future<void> addPaymentCard(String userId, PaymentCard card) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('paymentCards')
        .add(card.toMap());
  }

  /// Delete a payment card
  Future<void> deletePaymentCard(String userId, String cardId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('paymentCards')
        .doc(cardId)
        .delete();
  }

  // ─── Shipping Addresses ───────────────────────────────────────────────────

  Stream<List<ShippingAddress>> getShippingAddresses(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('shippingAddresses')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ShippingAddress.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addShippingAddress(String userId, ShippingAddress address) async {
    final docRef = _db.collection('users').doc(userId).collection('shippingAddresses').doc();
    
    if (address.isDefault) {
      await _clearDefaultShippingAddresses(userId);
    }
    
    await docRef.set(address.toMap());
  }

  Future<void> updateShippingAddress(String userId, ShippingAddress address) async {
    if (address.isDefault) {
      await _clearDefaultShippingAddresses(userId);
    }
    
    await _db
        .collection('users')
        .doc(userId)
        .collection('shippingAddresses')
        .doc(address.id)
        .update(address.toMap());
  }

  Future<void> deleteShippingAddress(String userId, String addressId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('shippingAddresses')
        .doc(addressId)
        .delete();
  }

  Future<void> setDefaultShippingAddress(String userId, String addressId) async {
    await _clearDefaultShippingAddresses(userId);
    await _db
        .collection('users')
        .doc(userId)
        .collection('shippingAddresses')
        .doc(addressId)
        .update({'isDefault': true});
  }
  
  Future<void> _clearDefaultShippingAddresses(String userId) async {
    final query = await _db
        .collection('users')
        .doc(userId)
        .collection('shippingAddresses')
        .where('isDefault', isEqualTo: true)
        .get();
        
    final batch = _db.batch();
    for (var doc in query.docs) {
      batch.update(doc.reference, {'isDefault': false});
    }
    await batch.commit();
  }

  // ─── Cart ─────────────────────────────────────────────────────────────────

  /// Stream of cart items for [userId]
  Stream<List<CartItem>> getCartItems(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('cartItems')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => CartItem.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Add a new item to the cart
  Future<void> addToCart(String userId, CartItem item) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('cartItems')
        .add(item.toMap());
  }

  /// Update the quantity of an existing cart item
  Future<void> updateCartItemQuantity(String userId, String cartItemId, int quantity) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('cartItems')
        .doc(cartItemId)
        .update({'quantity': quantity});
  }

  /// Remove an item from the cart
  Future<void> removeCartItem(String userId, String cartItemId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('cartItems')
        .doc(cartItemId)
        .delete();
  }

  /// Clears the cart in Firestore.
  Future<void> clearCart(String userId) async {
    try {
      final snap = await _db
          .collection('users')
          .doc(userId)
          .collection('cartItems')
          .get();
          
      final batch = _db.batch();
      for (var doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error clearing cart: $e');
    }
  }

  /// Migrates any legacy cart details from the user's document field ('cart')
  /// to the new subcollection ('cartItems'), then deletes the legacy field.
  Future<void> migrateLegacyCart(String userId) async {
    try {
      final userDoc = await _db.collection('users').doc(userId).get();
      if (userDoc.exists) {
        final data = userDoc.data();
        if (data != null && data.containsKey('cart')) {
          final legacyCart = data['cart'];
          if (legacyCart is List && legacyCart.isNotEmpty) {
            for (var item in legacyCart) {
              if (item is Map) {
                try {
                  final cartItem = CartItem.fromMap(Map<String, dynamic>.from(item));
                  await addToCart(userId, cartItem);
                } catch (e) {
                  debugPrint('Error migrating cart item: $e');
                }
              }
            }
          }
          // Remove the legacy cart field
          await _db.collection('users').doc(userId).update({
            'cart': FieldValue.delete(),
          });
          debugPrint('Legacy cart migrated and removed for user $userId.');
        }
      }
    } catch (e) {
      debugPrint('Error migrating legacy cart: $e');
    }
  }

  // ─── Orders ───────────────────────────────────────────────────────────────

  /// Saves a new order document under users/{userId}/orders/{orderId}.
  Future<void> placeOrder(String userId, Order order) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('orders')
          .doc(order.id)
          .set(order.toMap());
      debugPrint('Order ${order.id} saved to Firestore.');
    } catch (e) {
      debugPrint('Error placing order: $e');
      rethrow;
    }
  }

  /// Live stream of all orders for [userId], newest first.
  Stream<List<Order>> getOrders(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('orders')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => Order.fromMap(doc.data())).toList());
  }
}
