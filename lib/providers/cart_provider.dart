import 'package:flutter/material.dart';
import '../models/product_model.dart';

class CartItem {
  final Product product;
  int quantity;
  final String cartItemId; // ID unik: ${product.id}_${seller}

  CartItem({required this.product, required this.quantity, String? cartItemId})
    : cartItemId =
          cartItemId ?? '${product.id}_${product.name}_${product.sellerName}';

  @override
  String toString() =>
      'CartItem(id: $cartItemId, product: ${product.name}, qty: $quantity)';
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _cartItems = [];

  List<CartItem> get cartItems => _cartItems;

  // Menghitung total harga semua produk di cart
  double get totalPrice => _cartItems.fold(
    0.0,
    (sum, item) => sum + (item.product.price * item.quantity),
  );

  // Jumlah total item (termasuk quantity)
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  // Jumlah tipe produk berbeda
  int get uniqueProductCount => _cartItems.length;

  // Menambahkan produk ke cart dengan kombinasi ID produk + nama + seller name
  void addToCart(Product product) {
    // Buat ID unik berdasarkan ID produk + nama produk + seller name (lebih unique)
    final cartItemId = '${product.id}_${product.name}_${product.sellerName}';

    // Cek apakah produk dari seller ini sudah ada di cart
    final index = _cartItems.indexWhere(
      (item) => item.cartItemId == cartItemId,
    );

    if (index != -1) {
      // Produk sudah ada, tambah quantity
      _cartItems[index].quantity++;
      print(
        '✅ Quantity updated: ${_cartItems[index].product.name} - New qty: ${_cartItems[index].quantity}',
      );
    } else {
      // Produk baru, tambahkan ke cart
      _cartItems.add(
        CartItem(product: product, quantity: 1, cartItemId: cartItemId),
      );
      print('✅ New item added: ${product.name} from ${product.sellerName}');
      print('📦 Total items in cart: ${_cartItems.length}');
    }

    notifyListeners();
  }

  // Menghapus produk dari cart
  void removeFromCart(Product product) {
    final cartItemId = '${product.id}_${product.name}_${product.sellerName}';
    final beforeLength = _cartItems.length;
    _cartItems.removeWhere((item) => item.cartItemId == cartItemId);
    if (_cartItems.length < beforeLength) {
      print('🗑️ Item removed: ${product.name}');
    }
    notifyListeners();
  }

  // Mengubah quantity item
  void updateQuantity(Product product, int newQuantity) {
    final cartItemId = '${product.id}_${product.name}_${product.sellerName}';
    final index = _cartItems.indexWhere(
      (item) => item.cartItemId == cartItemId,
    );

    if (index != -1) {
      if (newQuantity > 0) {
        _cartItems[index].quantity = newQuantity;
      } else {
        removeFromCart(product);
      }
      notifyListeners();
    }
  }

  // Mengosongkan cart
  void clearCart() {
    _cartItems.clear();
    print('🧹 Cart cleared');
    notifyListeners();
  }

  // Debug: print semua item di cart
  void debugPrintCart() {
    print('\n=== CART DEBUG ===');
    print('Total items: ${_cartItems.length}');
    for (var i = 0; i < _cartItems.length; i++) {
      print('[$i] ${_cartItems[i]}');
    }
    print('Total price: Rp $totalPrice');
    print('==================\n');
  }
}
