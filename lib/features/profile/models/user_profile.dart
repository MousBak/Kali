class UserProfile {
  final String name;
  final String email;
  final double weight;
  final double height;
  final String activityLevel;
  final String goal;
  final String mode;
  final int dailyCalories;
  final int proteinTarget;
  final int carbTarget;
  final int fatTarget;

  UserProfile({
    required this.name,
    required this.email,
    required this.weight,
    required this.height,
    required this.activityLevel,
    required this.goal,
    required this.mode,
    required this.dailyCalories,
    required this.proteinTarget,
    required this.carbTarget,
    required this.fatTarget,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? 'Utilisateur',
      email: json['email'] ?? '',
      weight: (json['weight_kg'] as num?)?.toDouble() ?? 70.0,
      height: (json['height_cm'] as num?)?.toDouble() ?? 170.0,
      activityLevel: json['activity_level'] ?? 'moderate',
      goal: json['goal'] ?? 'perte_poids',
      mode: json['mode'] ?? 'light',
      dailyCalories: (json['daily_calories'] as num?)?.toInt() ?? 2000,
      proteinTarget: (json['protein_target'] as num?)?.toInt()
          ?? (json['protein_g'] as num?)?.toInt() ?? 150,
      carbTarget: (json['carb_target'] as num?)?.toInt()
          ?? (json['carbs_g'] as num?)?.toInt() ?? 200,
      fatTarget: (json['fat_target'] as num?)?.toInt()
          ?? (json['fat_g'] as num?)?.toInt() ?? 65,
    );
  }
}
