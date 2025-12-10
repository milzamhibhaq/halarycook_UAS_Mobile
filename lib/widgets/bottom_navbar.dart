import 'package:flutter/material.dart';
import 'package:hallarycook/screens/shop_page.dart';
import 'package:provider/provider.dart'; // Import provider
import '../providers/cart_provider.dart'; // CartProvider
import '../screens/cart_page.dart'; // CartPage
import '../screens/checkout_page.dart'; // CheckoutPage
import '../screens/profile_page.dart'; // ProfilePage

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF7C2531), // Maroon
        unselectedItemColor: Colors.grey.shade400,
        currentIndex: currentIndex,
        onTap: (index) {
          if (index == 2) {
            // Tombol Cart di tengah
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CartPage(), // Mengarahkan ke CartPage
              ),
            );
          } else if (index == 3) {
            // Tombol Checkout jika CartPage sudah dibuka
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ShopPage(), // Mengarahkan ke ShopPage
              ),
            );
          } else if (index == 4) {
            // Tombol Profile mengarah ke ProfilePage
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const ProfilePage(), // Mengarahkan ke ProfilePage
              ),
            );
          } else {
            onTap(index); // Navigasi normal untuk halaman lain
          }
        },
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'recipes',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF7C2531),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                children: [
                  const Icon(Icons.shopping_cart, color: Colors.white),
                  // Badge untuk jumlah produk dalam cart
                  Positioned(
                    right: 0, // Posisikan ke kanan
                    top: 0, // Posisikan ke atas
                    child: Consumer<CartProvider>(
                      builder: (context, cart, child) {
                        final itemCount = cart.cartItems.length;
                        return itemCount > 0
                            ? CircleAvatar(
                                radius: 10,
                                backgroundColor: Colors.white,
                                child: Text(
                                  '$itemCount',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Shop',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile', // Tombol Profile
          ),
        ],
      ),
    );
  }
}
