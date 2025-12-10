class OrderItem {
  final String productId;
  final String name;
  final String imageUrl;
  final int price;
  final int qty;
  final String unit;

  OrderItem({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.qty,
    required this.unit,
  });

  int get subtotal => price * qty;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      price: (json['price'] ?? 0) is int
          ? json['price']
          : int.tryParse(json['price'].toString()) ?? 0,
      qty: (json['qty'] ?? 0) is int
          ? json['qty']
          : int.tryParse(json['qty'].toString()) ?? 0,
      unit: json['unit'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'imageUrl': imageUrl,
    'price': price,
    'qty': qty,
    'unit': unit,
  };
}
