import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';

enum OrderStatus { delivered, processing, inTransit, returned }

class Order {
  final String id;
  final List<CartItem> items;
  final double total;
  final DateTime date;
  final OrderStatus status;
  final String deliveryAddress;

  Order({
    required this.id,
    required this.items,
    required this.total,
    required this.date,
    required this.status,
    required this.deliveryAddress,
  });

  String get statusText {
    switch (status) {
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.inTransit:
        return 'In Transit';
      case OrderStatus.returned:
        return 'Returned';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((e) => e.toMap()).toList(),
      'total': total,
      'date': Timestamp.fromDate(date),
      'status': status.name,
      'deliveryAddress': deliveryAddress,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    final rawItems = map['items'] as List<dynamic>? ?? [];
    final ts = map['date'];
    final date = ts is Timestamp
        ? ts.toDate()
        : (ts is DateTime ? ts : DateTime.now());

    OrderStatus parseStatus(String s) {
      switch (s) {
        case 'delivered':
          return OrderStatus.delivered;
        case 'inTransit':
          return OrderStatus.inTransit;
        case 'returned':
          return OrderStatus.returned;
        default:
          return OrderStatus.processing;
      }
    }

    return Order(
      id: map['id'] ?? '',
      items: rawItems
          .map((e) => CartItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      total: (map['total'] ?? 0).toDouble(),
      date: date,
      status: parseStatus(map['status'] ?? 'processing'),
      deliveryAddress: map['deliveryAddress'] ?? '',
    );
  }
}
