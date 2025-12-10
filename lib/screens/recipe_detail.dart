import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_api_service.dart';

class RecipeDetailPage extends StatefulWidget {
  final String mealId;

  const RecipeDetailPage({super.key, required this.mealId});

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  final _service = MealApiService();
  late Future<Meal?> _futureMeal;

  @override
  void initState() {
    super.initState();
    _futureMeal = _service.getMealDetail(widget.mealId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('recipe detail')),
      body: FutureBuilder<Meal?>(
        future: _futureMeal,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('Meal not found', textAlign: TextAlign.center),
            );
          }

          final meal = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(meal.thumbnail),
                ),
                const SizedBox(height: 16),
                Text(
                  meal.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  '${meal.category} • ${meal.area}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  'ingredients:',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...List.generate(meal.ingredients.length, (index) {
                  final ing = meal.ingredients[index];
                  final meas = meal.measures[index];
                  return Text('• $ing ${meas.isNotEmpty ? '($meas)' : ''}');
                }),
                const SizedBox(height: 16),
                Text(
                  'instructions:',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(meal.instructions),
              ],
            ),
          );
        },
      ),
    );
  }
}
