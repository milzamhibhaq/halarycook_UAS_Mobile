import 'package:flutter/material.dart';
import '../models/recipe_model.dart';

class RecipeDetail extends StatefulWidget {
  final Recipe recipe;
  const RecipeDetail({super.key, required this.recipe});

  @override
  State<RecipeDetail> createState() => _RecipeDetailState();
}

class _RecipeDetailState extends State<RecipeDetail> {
  late Recipe _recipe;
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    _recipe = widget.recipe;
  }

  void _toggleLike() {
    setState(() {
      _liked = !_liked;
      _recipe = Recipe(
        id: _recipe.id,
        nama: _recipe.nama,
        gambar: _recipe.gambar,
        bahan: _recipe.bahan,
        langkah: _recipe.langkah,
        like: _liked
            ? _recipe.like + 1
            : (_recipe.like > 0 ? _recipe.like - 1 : 0),
        komentar: _recipe.komentar,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_recipe.nama),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: _recipe.gambar.startsWith('http')
                  ? Image.network(
                      _recipe.gambar,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Icon(Icons.broken_image)),
                    )
                  : Image.asset(_recipe.gambar, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _recipe.nama,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              _liked ? Icons.favorite : Icons.favorite_border,
                              color: Colors.red,
                            ),
                            onPressed: _toggleLike,
                          ),
                          Text('${_recipe.like}'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Bahan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  ..._recipe.bahan.map(
                    (b) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Text('• $b'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Langkah',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  ..._recipe.langkah.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Text('${e.key + 1}. ${e.value}'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
