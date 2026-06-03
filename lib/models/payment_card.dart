
class PaymentCard {
  final String id;
  final String type;
  final String number;
  final String expiry;
  final String holder;
  final int color;

  PaymentCard({
    required this.id,
    required this.type,
    required this.number,
    required this.expiry,
    required this.holder,
    required this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'number': number,
      'expiry': expiry,
      'holder': holder,
      'color': color,
    };
  }

  factory PaymentCard.fromMap(Map<String, dynamic> map, String docId) {
    return PaymentCard(
      id: docId,
      type: map['type'] ?? 'VISA',
      number: map['number'] ?? '',
      expiry: map['expiry'] ?? '',
      holder: map['holder'] ?? '',
      color: map['color'] ?? 0xFF1A237E,
    );
  }
}
