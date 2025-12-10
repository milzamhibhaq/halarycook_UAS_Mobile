import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/shop_api_service.dart';
import 'product_detail_page.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final _service = ShopApiService();
  late Future<List<Product>> _futureProducts;

  @override
  void initState() {
    super.initState();
    // Default: mengambil produk tanpa pencarian
    _futureProducts = _service.getProducts();
  }

  // Fungsi untuk memulai pencarian
  Future<void> _searchProducts(String query) async {
    setState(() {
      if (query.isEmpty) {
        // Jika pencarian kosong, tampilkan semua produk
        _futureProducts = _service.getProducts();
      } else {
        // Panggil API pencarian jika ada query
        _futureProducts = _service.searchProducts(query);
      }
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _futureProducts = _service.getProducts(); // Mengambil ulang data produk
    });
    await _futureProducts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Products'),
        elevation: 0,
        backgroundColor: const Color(0xFF7C2531),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search bar yang bisa digunakan untuk pencarian produk
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (query) {
                _searchProducts(
                  query,
                ); // Memanggil fungsi pencarian saat mengetik
              },
              onSubmitted: (query) {
                _searchProducts(
                  query,
                ); // Memanggil pencarian saat menekan Enter
              },
            ),
          ),
          // Menampilkan produk atau status loading/error
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _futureProducts,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // 🔄 LOADING
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  // ❌ ERROR
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Error occurred:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _refresh,
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  // ℹ️ EMPTY
                  return const Center(
                    child: Text(
                      'No products found.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                final products = snapshot.data!;

                // ✅ SUCCESS
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 0.7,
                        ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final p = products[index];
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailPage(product: p),
                            ),
                          );
                        },
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(12),
                                  ),
                                  child: Image.network(
                                    p.imageUrl,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.image),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Rp ${p.price}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      p.unit,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
