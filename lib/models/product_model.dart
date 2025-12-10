// lib/models/product_model.dart
class Product {
  final String id;
  final String name;
  final int price;
  final String unit;
  final String imageUrl;
  final String description;
  final String sellerName;
  final String category;
  final int stock;
  final double rating;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.imageUrl,
    required this.description,
    required this.sellerName,
    required this.category,
    required this.stock,
    required this.rating,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0) is int
          ? json['price']
          : int.tryParse(json['price'].toString()) ?? 0,
      unit: json['unit'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      description: json['description'] ?? '',
      sellerName: json['sellerName'] ?? '',
      category: json['category'] ?? '',
      stock: (json['stock'] ?? 0) is int
          ? json['stock']
          : int.tryParse(json['stock'].toString()) ?? 0,
      rating: (json['rating'] ?? 0) is num
          ? (json['rating'] as num).toDouble()
          : double.tryParse(json['rating'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'unit': unit,
      'imageUrl': imageUrl,
      'description': description,
      'sellerName': sellerName,
      'category': category,
      'stock': stock,
      'rating': rating,
    };
  }
}
