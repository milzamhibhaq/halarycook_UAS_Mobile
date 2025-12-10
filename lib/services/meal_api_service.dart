import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class MealApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // Search by name
  Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse('$baseUrl/search.php?s=$query');

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final list = decoded['meals'];
      if (list == null) return [];
      final meals = (list as List)
          .map((e) => Meal.fromJson(e as Map<String, dynamic>))
          .toList();
      return _filterHalal(meals);
    } else {
      throw Exception('Gagal mengambil data (${response.statusCode})');
    }
  }

  // Filter by category (misal: "Chicken", "Beef", "Vegetarian")
  Future<List<Meal>> getMealsByCategory(String category) async {
    final uri = Uri.parse('$baseUrl/filter.php?c=$category');

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final list = decoded['meals'];
      if (list == null) return [];
      // NOTE: endpoint filter.php hanya mengembalikan idMeal, strMeal, strMealThumb
      // Kalau mau detail ingredients, kita panggil lookup per id (bisa dibuat versi lanjutan)
      final meals = (list as List)
          .map(
            (e) => Meal(
              id: e['idMeal'] ?? '',
              name: e['strMeal'] ?? '',
              category: category,
              area: '',
              instructions: '',
              thumbnail: e['strMealThumb'] ?? '',
              ingredients: const [],
              measures: const [],
            ),
          )
          .toList();
      // Disini belum bisa filter halal karena tidak ada ingredients.
      // Filter halal lebih aman kalau detail dipanggil.
      return meals;
    } else {
      throw Exception('Gagal mengambil data (${response.statusCode})');
    }
  }

  // Detail by ID (dipakai di halaman detail resep)
  Future<Meal?> getMealDetail(String id) async {
    final uri = Uri.parse('$baseUrl/lookup.php?i=$id');

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final list = decoded['meals'];
      if (list == null) return null;
      final meal = Meal.fromJson(list.first as Map<String, dynamic>);
      // kalau tidak halal, kita bisa return null
      return _isHalal(meal) ? meal : null;
    } else {
      throw Exception('Gagal mengambil detail ($id)');
    }
  }

  // 🔥 Bagian penting: FILTER HALAL
  List<Meal> _filterHalal(List<Meal> meals) {
    return meals.where(_isHalal).toList();
  }

  bool _isHalal(Meal meal) {
    // Daftar kata yang dianggap tidak halal
    const forbiddenKeywords = [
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
      'lard',
      'prosciutto',
    ];

    final ingredientsLower = meal.ingredients
        .map((e) => e.toLowerCase())
        .toList();

    for (final bad in forbiddenKeywords) {
      if (ingredientsLower.any((ing) => ing.contains(bad))) {
        return false;
      }
    }

    return true;
  }
}
