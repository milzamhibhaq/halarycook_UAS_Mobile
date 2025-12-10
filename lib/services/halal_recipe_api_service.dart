import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe_model.dart';

class HalalRecipeApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// Ambil resep halal dengan kata kunci tertentu (dipakai juga untuk search nantinya).
  Future<List<Recipe>> searchHalalRecipes(String query) async {
    final uri = Uri.parse('$_baseUrl/search.php?s=$query');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = decoded['meals'] as List<dynamic>?;

    if (meals == null) return [];

    final recipes = meals
        .map((e) => _fromMealJson(e as Map<String, dynamic>))
        .where((r) => _isHalal(r))
        .toList();

    return recipes;
  }

  /// Default data untuk halaman Home (misal: resep ayam).
  Future<List<Recipe>> getDefaultHalalRecipes() {
    // Bisa kamu ganti: 'beef', 'rice', 'soup', dll sesuai selera
    return searchHalalRecipes('chicken');
  }

  /// Konversi JSON TheMealDB -> Recipe kamu sendiri.
  Recipe _fromMealJson(Map<String, dynamic> json) {
    final bahan = <String>[];
    final langkah = <String>[];

    // Ambil ingredient1..20 + measurenya
    for (var i = 1; i <= 20; i++) {
      final ing = json['strIngredient$i'];
      final meas = json['strMeasure$i'];

      if (ing != null && ing.toString().trim().isNotEmpty) {
        final ingText = meas != null && meas.toString().trim().isNotEmpty
            ? '${meas.toString().trim()} ${ing.toString().trim()}'
            : ing.toString().trim();
        bahan.add(ingText);
      }
    }

    final instructions = (json['strInstructions'] ?? '').toString();
    if (instructions.isNotEmpty) {
      langkah.addAll(
        instructions.split(RegExp(r'\r?\n')).where((s) => s.trim().isNotEmpty),
      );
    }

    return Recipe(
      id: int.tryParse(json['idMeal']?.toString() ?? '') ?? 0,
      nama: json['strMeal']?.toString() ?? 'Tanpa Nama',
      gambar: json['strMealThumb']?.toString() ?? '',
      bahan: bahan,
      langkah: langkah,
      like: 0, // dari API nggak ada, kita set 0 dulu
      komentar: 0, // sama
    );
  }

  /// Cek apakah sebuah resep halal berdasarkan bahan.
  bool _isHalal(Recipe recipe) {
    const forbidden = [
      'pork',
      'ham',
      'bacon',
      'wine',
      'rum',
      'vodka',
      'beer',
      'ale',
      'whisky',
      'whiskey',
      'gin',
      'prosciutto',
      'lard',
      'salami',
    ];

    final lower = recipe.bahan.join(' ').toLowerCase();
    return !forbidden.any((word) => lower.contains(word));
  }
}
