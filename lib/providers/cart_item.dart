// lib/providers/cart_item.dart
import '../models/product_model.dart'; // Import model Product

// CartItem class untuk menyimpan produk dan quantity
class CartItem {
  final Product product; // Produk yang ada di cart
  int quantity; // Jumlah produk dalam cart

  CartItem({required this.product, required this.quantity});
}
