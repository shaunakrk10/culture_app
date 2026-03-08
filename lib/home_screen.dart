import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'widgets.dart';
import 'user_profile.dart';
import 'user_storage.dart';
import 'day_storage.dart';
import 'updated_api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserProfile? _profile;
  RecommendationResponse? _response;
  bool _isLoading = true;
  String? _error;

  final int _consumedCal = 1320;
  final double _consumedProtein = 84;
  final double _consumedFat = 36;
  final double _consumedCarbs = 148;
  final double _consumedFiber = 20;

  final List<String> _loggedMeals = ['Breakfast', 'Lunch'];

  int _dayIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await UserStorage.loadUserProfile();
      final savedDayIndex = await DayStorage.loadDayIndex();

      if (profile == null) {
        if (!mounted) return;
        setState(() {
          _profile = null;
          _response = null;
          _dayIndex = savedDayIndex;
          _isLoading = false;
          _error = 'No profile found.';
        });
        return;
      }

      final response = await ApiService().getRecommendations(
        age: profile.age,
        weight: profile.weight,
        height: profile.height,
        gender: profile.gender,
        goal: profile.goal,
        cuisines: profile.cuisines,
        activityLevel: profile.activityLevel,
        topK: 4,
      );

      if (!mounted) return;
      setState(() {
        _profile = profile;
        _response = response;
        _dayIndex = savedDayIndex;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _profile = null;
        _response = null;
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  List<_DisplayedMeal> _buildTodayMeals() {
    final recs = _response?.recommendations ?? [];

    if (recs.isEmpty) {
      return [
        _DisplayedMeal(
          mealType: 'Breakfast',
          name: 'No recommendation yet',
          calories: 0,
          protein: 0,
          emoji: '🥣',
        ),
        _DisplayedMeal(
          mealType: 'Lunch',
          name: 'No recommendation yet',
          calories: 0,
          protein: 0,
          emoji: '🍛',
        ),
        _DisplayedMeal(
          mealType: 'Snack',
          name: 'No recommendation yet',
          calories: 0,
          protein: 0,
          emoji: '🍎',
        ),
        _DisplayedMeal(
          mealType: 'Dinner',
          name: 'No recommendation yet',
          calories: 0,
          protein: 0,
          emoji: '🍽️',
        ),
      ];
    }

    final sorted = [...recs]..sort((a, b) => b.score.compareTo(a.score));

    final snacks = sorted.where((r) => r.calories < 600).toList();
    final mains = sorted.where((r) => r.calories >= 600).toList();

    RecipeRecommendation pick(List<RecipeRecommendation> list, int index) {
      if (list.isEmpty) return sorted[index % sorted.length];
      return list[index % list.length];
    }

    final breakfast = pick(mains, 0);
    final lunch = pick(mains, 1);
    final snack = pick(snacks, 0);
    final dinner = pick(mains, 2);

    return [
      _DisplayedMeal(
        mealType: 'Breakfast',
        name: breakfast.name,
        calories: breakfast.calories,
        protein: breakfast.protein.round(),
        emoji: '🥣',
      ),
      _DisplayedMeal(
        mealType: 'Lunch',
        name: lunch.name,
        calories: lunch.calories,
        protein: lunch.protein.round(),
        emoji: '🍛',
      ),
      _DisplayedMeal(
        mealType: 'Snack',
        name: snack.name,
        calories: snack.calories,
        protein: snack.protein.round(),
        emoji: '🍎',
      ),
      _DisplayedMeal(
        mealType: 'Dinner',
        name: dinner.name,
        calories: dinner.calories,
        protein: dinner.protein.round(),
        emoji: '🍽️',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_profile == null) {
      return Center(child: Text(_error ?? 'No profile found.'));
    }

    final p = _profile!;
    final todayMeals = _buildTodayMeals();
    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final todayLabel = dayLabels[_dayIndex];
    final todayIndex = _dayIndex;

    return Column(
      children: [
        GradientHeader(
          bottomRadius: 32,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good morning 🌿',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Hello, ${p.name}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        p.goal,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    CalorieRing(
                      consumed: _consumedCal,
                      target: p.targetCalories.toInt(),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            MacroBar(
                              label: 'Protein',
                              value: _consumedProtein,
                              max: p.proteinGrams,
                              color: const Color(0xFF34D399),
                            ),
                            MacroBar(
                              label: 'Fat',
                              value: _consumedFat,
                              max: p.fatGrams,
                              color: AppTheme.accent,
                            ),
                            MacroBar(
                              label: 'Carbs',
                              value: _consumedCarbs,
                              max: p.carbGrams,
                              color: const Color(0xFF60A5FA),
                            ),
                            MacroBar(
                              label: 'Fiber',
                              value: _consumedFiber,
                              max: p.fiberGrams,
                              color: const Color(0xFFA78BFA),
                              compact: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.6,
                    children: [
                      _StatCard(
                        icon: '⚖️',
                        label: 'Weight',
                        value: '${p.weight.toStringAsFixed(0)} kg',
                      ),
                      _StatCard(
                        icon: '🔥',
                        label: 'BMR',
                        value: '${p.bmr.toStringAsFixed(0)} kcal',
                      ),
                      _StatCard(
                        icon: '🌍',
                        label: 'Cuisines',
                        value: p.cuisinesDisplay,
                      ),
                      _StatCard(
                        icon: '🏃',
                        label: 'Activity',
                        value: p.activityLevel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(title: "Today's Meals — $todayLabel"),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: AppTheme.textMid,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ...todayMeals.map((meal) {
                    final isLogged = _loggedMeals.contains(meal.mealType);
                    return _TodayMealCard(
                      meal: meal,
                      isLogged: isLogged,
                      onLog: () {
                        setState(() {
                          if (isLogged) {
                            _loggedMeals.remove(meal.mealType);
                          } else {
                            _loggedMeals.add(meal.mealType);
                          }
                        });
                      },
                    );
                  }),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        await DayStorage.nextDay();
                        await _load();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.teal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Next Day',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'This Week'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration,
                    child: Row(
                      children: List.generate(7, (i) {
                        final day = dayLabels[i];
                        final isToday = i == todayIndex;
                        final isDone = i < todayIndex;

                        return Expanded(
                          child: Column(
                            children: [
                              Text(
                                day,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isToday
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isToday
                                      ? AppTheme.teal
                                      : AppTheme.textMid,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDone
                                      ? AppTheme.teal
                                      : (isToday
                                          ? AppTheme.teal.withOpacity(0.12)
                                          : const Color(0xFFF1F5F9)),
                                  border: isToday
                                      ? Border.all(
                                          color: AppTheme.teal,
                                          width: 2,
                                        )
                                      : null,
                                ),
                                child: Center(
                                  child: isDone
                                      ? const Text(
                                          '✓',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        )
                                      : (isToday
                                          ? const Text(
                                              '📍',
                                              style: TextStyle(fontSize: 13),
                                            )
                                          : const SizedBox()),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DisplayedMeal {
  final String name;
  final int calories;
  final int protein;
  final String emoji;
  final String mealType;

  _DisplayedMeal({
    required this.name,
    required this.calories,
    required this.protein,
    required this.emoji,
    required this.mealType,
  });
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMid,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayMealCard extends StatelessWidget {
  final _DisplayedMeal meal;
  final bool isLogged;
  final VoidCallback onLog;

  const _TodayMealCard({
    required this.meal,
    required this.isLogged,
    required this.onLog,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isLogged ? const Color(0xFFF0FDF9) : AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLogged ? AppTheme.tealMid : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(meal.emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.mealType.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.tealMid,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  '${meal.calories} kcal · ${meal.protein}g protein',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMid,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onLog,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isLogged ? AppTheme.tealMid : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isLogged ? '✓ Logged' : 'Log',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isLogged ? Colors.white : AppTheme.textMid,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}