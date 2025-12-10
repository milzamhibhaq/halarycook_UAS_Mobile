import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider
import '../providers/cart_provider.dart'; // CartProvider
import '../screens/checkout_page.dart'; // CheckoutPage

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>(); // Mengakses CartProvider

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Belanja')),
      body: cart.cartItems.isEmpty
          ? const Center(child: Text('Keranjang belanja kosong'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.cartItems.length,
                    itemBuilder: (context, index) {
                      final cartItem = cart.cartItems[index];
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            cartItem.product.imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.image),
                          ),
                        ),
                        title: Text(cartItem.product.name),
                        subtitle: Text('Rp ${cartItem.product.price}'),
                        trailing: Text('x${cartItem.quantity}'),
                      );
                    },
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Total Harga: Rp ${cart.totalPrice}', // Total harga dihitung dengan benar
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Navigasi ke CheckoutPage
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CheckoutPage()),
                    );
                  },
                  child: const Text('Lanjutkan ke Pembayaran'),
                ),
              ],
            ),
    );
  }
}
