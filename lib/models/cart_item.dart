import 'product.dart';

class CartItem {
  final String? id;
  final Product product;
  int quantity;
  String selectedSize;
  String selectedColor;

  CartItem({
    this.id,
    required this.product,
    this.quantity = 1,
    required this.selectedSize,
    required this.selectedColor,
  });

  double get totalPrice => product.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'product': product.toMap(),
      'quantity': quantity,
      'selectedSize': selectedSize,
      'selectedColor': selectedColor,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map, [String? id]) {
    return CartItem(
      id: id,
      product: Product.fromMap(Map<String, dynamic>.from(map['product'] ?? {})),
      quantity: map['quantity'] ?? 1,
      selectedSize: map['selectedSize'] ?? '',
      selectedColor: map['selectedColor'] ?? '',
    );
  }
}
