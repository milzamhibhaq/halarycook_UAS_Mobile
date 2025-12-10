import 'dart:convert';

class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final List<String> ingredients;
  final List<String> measures;

  Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.ingredients,
    required this.measures,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    // TheMealDB pakai strIngredient1..20 & strMeasure1..20
    final ingredients = <String>[];
    final measures = <String>[];

    for (int i = 1; i <= 20; i++) {
      final ing = json['strIngredient$i'];
      final meas = json['strMeasure$i'];

      if (ing != null && ing.toString().trim().isNotEmpty) {
        ingredients.add(ing.toString());
        measures.add(meas?.toString() ?? '');
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      instructions: json['strInstructions'] ?? '',
      thumbnail: json['strMealThumb'] ?? '',
      ingredients: ingredients,
      measures: measures,
    );
  }

  /// Optional: buat dari response String JSON langsung
  static List<Meal> listFromResponse(String body) {
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final list = decoded['meals'];
    if (list == null) return [];
    return (list as List)
        .map((e) => Meal.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
