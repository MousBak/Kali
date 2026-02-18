class FoodItem {
  final String id;
  final String name;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final String? imageUrl;
  final DateTime? consumedAt;

  const FoodItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.imageUrl,
    this.consumedAt,
  });
  
  // Mock factory
  factory FoodItem.mock() {
    return const FoodItem(
      id: "1",
      name: "Grilled Chicken Salad",
      calories: 450,
      protein: 40,
      carbs: 15,
      fat: 20,
    );
  }
}
