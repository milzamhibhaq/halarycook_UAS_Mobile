import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider
import '../providers/cart_provider.dart'; // CartProvider

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>(); // Mengakses CartProvider

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: cart.cartItems.isEmpty
          ? const Center(child: Text('shopping cart is empty'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order Summary:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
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
                          trailing: Text(
                            'x${cartItem.quantity}', // Menampilkan quantity
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      'Total Price: Rp ${cart.totalPrice}', // Total harga dihitung dengan benar
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Process checkout here
                      // Tambahkan order ke MockAPI, dan tampilkan pesan
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('successfully paid!')),
                      );
                      cart.clearCart(); // Kosongkan cart setelah checkout
                    },
                    child: const Text('Pay Now'),
                  ),
                ],
              ),
            ),
    );
  }
}
