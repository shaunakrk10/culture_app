import 'package:flutter/material.dart';
import 'user_profile.dart';
import 'user_storage.dart';

class DietPlanScreen extends StatefulWidget {
  const DietPlanScreen({super.key});

  @override
  State<DietPlanScreen> createState() => _DietPlanScreenState();
}

class _DietPlanScreenState extends State<DietPlanScreen> {
  UserProfile? profile;
  bool isLoading = true;

  double bmr = 0;
  double maintenanceCalories = 0;
  double targetCalories = 0;
  double proteinGrams = 0;
  double fatGrams = 0;
  double carbGrams = 0;

  @override
  void initState() {
    super.initState();
    loadAndCalculate();
  }

  Future<void> loadAndCalculate() async {
    final loadedProfile = await UserStorage.loadUserProfile();

    if (loadedProfile != null) {
      final calculatedBmr = calculateBmr(loadedProfile);
      final calculatedMaintenance =
          calculatedBmr * activityMultiplier(loadedProfile.activityLevel);
      final calculatedTarget =
          adjustCaloriesForGoal(calculatedMaintenance, loadedProfile.goal);

      final protein = loadedProfile.weight * 1.8;
      final fat = (calculatedTarget * 0.25) / 9;
      final carbs = (calculatedTarget - (protein * 4) - (fat * 9)) / 4;

      setState(() {
        profile = loadedProfile;
        bmr = calculatedBmr;
        maintenanceCalories = calculatedMaintenance;
        targetCalories = calculatedTarget;
        proteinGrams = protein;
        fatGrams = fat;
        carbGrams = carbs > 0 ? carbs : 0;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  double calculateBmr(UserProfile user) {
    if (user.gender == 'Male') {
      return 10 * user.weight + 6.25 * user.height - 5 * user.age + 5;
    } else if (user.gender == 'Female') {
      return 10 * user.weight + 6.25 * user.height - 5 * user.age - 161;
    } else {
      final maleValue =
          10 * user.weight + 6.25 * user.height - 5 * user.age + 5;
      final femaleValue =
          10 * user.weight + 6.25 * user.height - 5 * user.age - 161;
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



  Widget infoCard(String title, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF134E4A),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Diet Plan'),
        backgroundColor: const Color(0xFF115E59),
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
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : profile == null
                ? const Center(
                    child: Text(
                      'No user data found.',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  )
                : SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Plan for ${profile!.name}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 20),
                          infoCard('BMR', '${bmr.toStringAsFixed(0)} kcal/day'),
                          const SizedBox(height: 16),
                          infoCard(
                            'Maintenance Calories',
                            '${maintenanceCalories.toStringAsFixed(0)} kcal/day',
                          ),
                          const SizedBox(height: 16),
                          infoCard(
                            'Target Calories',
                            '${targetCalories.toStringAsFixed(0)} kcal/day',
                          ),
                          const SizedBox(height: 16),
                          infoCard(
                            'Protein',
                            '${proteinGrams.toStringAsFixed(0)} g/day',
                          ),
                          const SizedBox(height: 16),
                          infoCard(
                            'Fat',
                            '${fatGrams.toStringAsFixed(0)} g/day',
                          ),
                          const SizedBox(height: 16),
                          infoCard(
                            'Carbs',
                            '${carbGrams.toStringAsFixed(0)} g/day',
                          ),
                    
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}