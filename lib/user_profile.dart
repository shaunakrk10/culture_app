class UserProfile {
  final String name;
  final int age;
  final double height;
  final double weight;
  final String gender;
  final String goal;
  final List<String> cuisines;
  final String activityLevel;
  final String purchasePreference;

  final double bmr;
  final double maintenanceCalories;
  final double targetCalories;
  final double proteinGrams;
  final double fatGrams;
  final double carbGrams;
  final double fiberGrams;

  const UserProfile({
    required this.name,
    required this.age,
    required this.height,
    required this.weight,
    required this.gender,
    required this.goal,
    required this.cuisines,
    required this.activityLevel,
    required this.purchasePreference,
    required this.bmr,
    required this.maintenanceCalories,
    required this.targetCalories,
    required this.proteinGrams,
    required this.fatGrams,
    required this.carbGrams,
    required this.fiberGrams,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'height': height,
      'weight': weight,
      'gender': gender,
      'goal': goal,
      'cuisines': cuisines,
      'activityLevel': activityLevel,
      'purchasePreference': purchasePreference,
      'bmr': bmr,
      'maintenanceCalories': maintenanceCalories,
      'targetCalories': targetCalories,
      'proteinGrams': proteinGrams,
      'fatGrams': fatGrams,
      'carbGrams': carbGrams,
      'fiberGrams': fiberGrams,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final dynamic cuisinesRaw = map['cuisines'];
    List<String> parsedCuisines;

    if (cuisinesRaw is List) {
      parsedCuisines = cuisinesRaw.map((e) => e.toString()).toList();
    } else if (map['cuisine'] != null) {
      parsedCuisines = [map['cuisine'].toString()];
    } else {
      parsedCuisines = ['American'];
    }

    return UserProfile(
      name: map['name']?.toString() ?? '',
      age: (map['age'] as num?)?.toInt() ?? 0,
      height: (map['height'] as num?)?.toDouble() ?? 0,
      weight: (map['weight'] as num?)?.toDouble() ?? 0,
      gender: map['gender']?.toString() ?? 'Other',
      goal: map['goal']?.toString() ?? 'Maintain Weight',
      cuisines: parsedCuisines,
      activityLevel: map['activityLevel']?.toString() ?? 'Moderate',
      purchasePreference: map['purchasePreference']?.toString() ?? 'grocery',
      bmr: (map['bmr'] as num?)?.toDouble() ?? 0,
      maintenanceCalories:
          (map['maintenanceCalories'] as num?)?.toDouble() ?? 0,
      targetCalories: (map['targetCalories'] as num?)?.toDouble() ?? 0,
      proteinGrams: (map['proteinGrams'] as num?)?.toDouble() ?? 0,
      fatGrams: (map['fatGrams'] as num?)?.toDouble() ?? 0,
      carbGrams: (map['carbGrams'] as num?)?.toDouble() ?? 0,
      fiberGrams: (map['fiberGrams'] as num?)?.toDouble() ?? 28,
    );
  }

  String get primaryCuisine =>
      cuisines.isNotEmpty ? cuisines.first : 'American';

  String get cuisinesDisplay => cuisines.join(', ');
}