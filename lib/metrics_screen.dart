import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'user_profile.dart';
import 'user_storage.dart';
import 'main_shell.dart';

class MetricsScreen extends StatefulWidget {
  const MetricsScreen({super.key});

  @override
  State<MetricsScreen> createState() => _MetricsScreenState();
}

class _MetricsScreenState extends State<MetricsScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();

  String? selectedGender = 'Male';
  String? selectedGoal = 'Maintain Weight';
  String? selectedActivity = 'Moderate';
  String? selectedPurchasePreference = 'grocery';

  final List<String> genders = ['Male', 'Female', 'Other'];
  final List<String> goals = [
    'Lose Weight',
    'Maintain Weight',
    'Gain Muscle',
  ];
  final List<String> activityLevels = ['Low', 'Moderate', 'High'];

  final List<String> cuisineOptions = [
    'American',
    'Mexican',
    'African',
    'Middle Eastern',
    'Mediterranean',
    'Indian',
    'Japanese',
    'South East Asian',
  ];

  final Set<String> selectedCuisines = {'American'};

  InputDecoration inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  double calculateBmr({
    required int age,
    required double weight,
    required double height,
    required String gender,
  }) {
    if (gender == 'Male') {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else if (gender == 'Female') {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    } else {
      final maleValue = 10 * weight + 6.25 * height - 5 * age + 5;
      final femaleValue = 10 * weight + 6.25 * height - 5 * age - 161;
      return (maleValue + femaleValue) / 2;
    }
  }

  double activityMultiplier(String activityLevel) {
    switch (activityLevel) {
      case 'Low':
        return 1.2;
      case 'Moderate':
        return 1.55;
      case 'High':
        return 1.725;
      default:
        return 1.2;
    }
  }

  double adjustCaloriesForGoal(double maintenance, String goal) {
    switch (goal) {
      case 'Lose Weight':
        return maintenance - 400;
      case 'Gain Muscle':
        return maintenance + 250;
      case 'Maintain Weight':
      default:
        return maintenance;
    }
  }

  Future<void> submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedCuisines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one cuisine')),
      );
      return;
    }

    final name = nameController.text.trim();
    final age = int.parse(ageController.text.trim());
    final height = double.parse(heightController.text.trim());
    final weight = double.parse(weightController.text.trim());
    final gender = selectedGender!;
    final goal = selectedGoal!;
    final activity = selectedActivity!;
    final purchasePreference = selectedPurchasePreference!;

    final bmr = calculateBmr(
      age: age,
      weight: weight,
      height: height,
      gender: gender,
    );
    final maintenance = bmr * activityMultiplier(activity);
    final targetCalories = adjustCaloriesForGoal(maintenance, goal);

    final protein = goal == 'Gain Muscle'
        ? weight * 2.0
        : goal == 'Lose Weight'
            ? weight * 1.8
            : weight * 1.4;
    final fat = (targetCalories * 0.25) / 9;
    final carbs = (targetCalories - (protein * 4) - (fat * 9)) / 4;
    const fiber = 28.0;

    final profile = UserProfile(
      name: name,
      age: age,
      height: height,
      weight: weight,
      gender: gender,
      goal: goal,
      cuisines: selectedCuisines.toList(),
      activityLevel: activity,
      purchasePreference: purchasePreference,
      bmr: bmr,
      maintenanceCalories: maintenance,
      targetCalories: targetCalories,
      proteinGrams: protein,
      fatGrams: fat,
      carbGrams: carbs > 0 ? carbs : 0,
      fiberGrams: fiber,
    );

    await UserStorage.saveUserProfile(profile);

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Information'),
        backgroundColor: AppTheme.teal,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF115E59),
              Color(0xFF0D9488),
              Color(0xFFCCFBF1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.94),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Set up your profile',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: nameController,
                          decoration: inputStyle('Name'),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: ageController,
                          keyboardType: TextInputType.number,
                          decoration: inputStyle('Age'),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your age';
                            }
                            if (int.tryParse(value.trim()) == null) {
                              return 'Enter a valid age';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: heightController,
                          keyboardType: TextInputType.number,
                          decoration: inputStyle('Height (cm)'),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your height';
                            }
                            if (double.tryParse(value.trim()) == null) {
                              return 'Enter a valid height';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: weightController,
                          keyboardType: TextInputType.number,
                          decoration: inputStyle('Weight (kg)'),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your weight';
                            }
                            if (double.tryParse(value.trim()) == null) {
                              return 'Enter a valid weight';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedGender,
                          decoration: inputStyle('Gender'),
                          items: genders
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => selectedGender = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedGoal,
                          decoration: inputStyle('Goal'),
                          items: goals
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => selectedGoal = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedActivity,
                          decoration: inputStyle('Activity Level'),
                          items: activityLevels
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => selectedActivity = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedPurchasePreference,
                          decoration: inputStyle('Meal Option'),
                          items: const [
                            DropdownMenuItem(
                              value: 'grocery',
                              child: Text('Cook at Home'),
                            ),
                            DropdownMenuItem(
                              value: 'premade',
                              child: Text('Premade Meals'),
                            ),
                            DropdownMenuItem(
                              value: 'hellofresh',
                              child: Text('HelloFresh Kit'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() => selectedPurchasePreference = value);
                          },
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Preferred Cuisines',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: cuisineOptions.map((cuisine) {
                            final isSelected =
                                selectedCuisines.contains(cuisine);
                            return FilterChip(
                              label: Text(cuisine),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    selectedCuisines.add(cuisine);
                                  } else {
                                    selectedCuisines.remove(cuisine);
                                  }
                                });
                              },
                              selectedColor: AppTheme.teal.withOpacity(0.18),
                              checkmarkColor: AppTheme.teal,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? AppTheme.tealDark
                                    : AppTheme.textDark,
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? AppTheme.teal
                                    : const Color(0xFFE2E8F0),
                              ),
                              backgroundColor: Colors.white,
                            );
                          }).toList(),
                        ),
                        if (selectedCuisines.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              'Select at least one cuisine',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: submitForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.teal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}