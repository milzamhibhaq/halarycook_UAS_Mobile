import 'order_item_model.dart';

class Order {
  final String id;
  final List<OrderItem> items;
  final int totalPrice;
  final String status; // dikemas, dikirim, selesai, dibatalkan
  final String address;
  final String paymentMethod;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.address,
    required this.paymentMethod,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>? ?? [];

    return Order(
      id: json['id']?.toString() ?? '',
      items: itemsJson
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalPrice: (json['totalPrice'] ?? 0) is int
          ? json['totalPrice']
          : int.tryParse(json['totalPrice'].toString()) ?? 0,
      status: json['status'] ?? 'dikemas',
      address: json['address'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    "items": items.map((e) => e.toJson()).toList(),
    "totalPrice": totalPrice,
    "status": status,
    "address": address,
    "paymentMethod": paymentMethod,
    "createdAt": createdAt.toIso8601String(),
  };
}
