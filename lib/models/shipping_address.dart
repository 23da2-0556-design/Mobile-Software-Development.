class ShippingAddress {
  final String id;
  final String label;
  final String address;
  final String phone;
  final bool isDefault;

  ShippingAddress({
    required this.id,
    required this.label,
    required this.address,
    required this.phone,
    this.isDefault = false,
  });

  factory ShippingAddress.fromMap(Map<String, dynamic> map, String id) {
    return ShippingAddress(
      id: id,
      label: map['label'] ?? '',
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
      isDefault: map['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'address': address,
      'phone': phone,
      'isDefault': isDefault,
    };
  }
}
