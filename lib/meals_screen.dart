import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'widgets.dart';
import 'user_profile.dart';
import 'user_storage.dart';
import 'updated_api_service.dart';
import 'cart_screen.dart';
import 'services/cart_service.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  UserProfile? _profile;
  RecommendationResponse? _response;
  bool _loading = true;
  String? _error;
  int _purchaseModeIndex = 0;

  final List<String> _purchaseModes = [
    '🛒 Cook Home',
    '🍱 Premade',
    '📦 HelloFresh',
  ];

  @override
  void initState() {
    super.initState();
    _loadEverything();
  }

  Future<void> _loadEverything() async {
    try {
      final profile = await UserStorage.loadUserProfile();

      if (profile == null) {
        if (!mounted) return;
        setState(() {
          _profile = null;
          _response = null;
          _loading = false;
          _error = 'No user profile found.';
        });
        return;
      }

      final purchaseIndex = profile.purchasePreference == 'grocery'
          ? 0
          : profile.purchasePreference == 'premade'
              ? 1
              : 2;

      final response = await ApiService().getRecommendations(
        age: profile.age,
        weight: profile.weight,
        height: profile.height,
        gender: profile.gender,
        goal: profile.goal,
        cuisines: profile.cuisines,
        activityLevel: profile.activityLevel,
        topK: 5,
      );

      if (!mounted) return;

      setState(() {
        _profile = profile;
        _response = response;
        _purchaseModeIndex = purchaseIndex;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _profile = null;
        _response = null;
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GradientHeader(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Meal Plan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 14),
                  child: Text(
                    _profile == null
                        ? 'Loading profile...'
                        : 'Personalized for ${_profile!.cuisinesDisplay} · ${_profile!.goal}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 13,
                    ),
                  ),
                ),
                PillToggle(
                  options: _purchaseModes,
                  selected: _purchaseModeIndex,
                  onChanged: (i) => setState(() => _purchaseModeIndex = i),
                ),
              ],
            ),
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textMid),
          ),
        ),
      );
    }

    final response = _response;
    if (response == null) {
      return const Center(
        child: Text(
          'No recommendations available.',
          style: TextStyle(color: AppTheme.textMid),
        ),
      );
    }

    final nutrition = response.nutrition;
    final recommendations = response.recommendations;

    return RefreshIndicator(
      onRefresh: _loadEverything,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.teal.withOpacity(0.07),
              border: Border.all(
                color: AppTheme.teal.withOpacity(0.2),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily Nutrition Targets',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _infoChip('Calories', '${nutrition.targetCalories} kcal'),
                    _infoChip('Protein', '${nutrition.proteinG} g'),
                    _infoChip('Carbs', '${nutrition.carbsG} g'),
                    _infoChip('Fat', '${nutrition.fatG} g'),
                    _infoChip('Fiber', '${nutrition.fiberG} g'),
                  ],
                ),
                if (response.message != null && response.message!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    response.message!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMid,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Recommended Meals',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 12),
          if (recommendations.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Text(
                'No recipes matched your selected cuisines yet.',
                style: TextStyle(color: AppTheme.textMid),
              ),
            )
          else
            ...recommendations.map(
              (meal) => _RecommendationCard(
                recommendation: meal,
                purchaseModeIndex: _purchaseModeIndex,
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: AppTheme.textDark),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final RecipeRecommendation recommendation;
  final int purchaseModeIndex;

  const _RecommendationCard({
    required this.recommendation,
    required this.purchaseModeIndex,
  });

  Future<void> _openCart(BuildContext context) async {
    try {
      final cart = await CartService().addSingleMeal(recommendation.name);

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CartScreen(cart: cart),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not build cart: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x09000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppTheme.tealMid.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text('🍽️', style: TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recommendation.cuisine.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.tealMid,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        recommendation.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark,
                        ),
                      ),
                      Text(
                        '${recommendation.calories} kcal · score ${recommendation.score.toStringAsFixed(1)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMid,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: MacroChip(
                    label: 'Protein',
                    value: '${recommendation.protein.toStringAsFixed(1)}g',
                    color: const Color(0xFF34D399),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MacroChip(
                    label: 'Fat',
                    value: '${recommendation.fat.toStringAsFixed(1)}g',
                    color: AppTheme.accent,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MacroChip(
                    label: 'Carbs',
                    value: '${recommendation.carbs.toStringAsFixed(1)}g',
                    color: const Color(0xFF60A5FA),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _PurchaseAction(
              modeIndex: purchaseModeIndex,
              mealName: recommendation.name,
              onPressed: () => _openCart(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _PurchaseAction extends StatelessWidget {
  final int modeIndex;
  final String mealName;
  final VoidCallback onPressed;

  const _PurchaseAction({
    required this.modeIndex,
    required this.mealName,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (modeIndex == 0) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Text('🏠', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Cook at home',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.teal,
                    ),
                  ),
                  Text(
                    'Build an ingredient cart for this meal',
                    style: TextStyle(fontSize: 11, color: AppTheme.textMid),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text('Build Kit'),
            ),
          ],
        ),
      );
    } else if (modeIndex == 1) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Text('🍱', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order premade',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFB45309),
                    ),
                  ),
                  Text(
                    'Build a cart inspired by $mealName',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMid),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text('Cart'),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Text('📦', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HelloFresh-style kit',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF166534),
                    ),
                  ),
                  Text(
                    'Create a cost-effective kit for $mealName',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMid),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text('Add Box'),
            ),
          ],
        ),
      );
    }
  }
}