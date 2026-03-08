import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'user_profile.dart';
import 'user_storage.dart';
import 'starting_page.dart';
import 'day_storage.dart';
import 'metrics_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await UserStorage.loadUserProfile();
    if (mounted) {
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    }
  }

  Future<void> _resetProfile() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Reset Profile?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'This will clear all your data and take you back to onboarding.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await UserStorage.clearUserProfile();
      await DayStorage.resetDay();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const StartScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_profile == null) return const Center(child: Text('No profile found.'));

    final p = _profile!;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppTheme.headerGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 2.5,
                        ),
                      ),
                      child: const Center(
                        child: Text('🌿', style: TextStyle(fontSize: 38)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      p.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.cuisinesDisplay} · ${p.goal}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Text(
                        _prefLabel(p.purchasePreference),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              children: [
                _SectionCard(
                  title: 'Body Metrics',
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.6,
                    children: [
                      _MetricTile(label: 'Age', value: '${p.age}', unit: 'yrs'),
                      _MetricTile(
                        label: 'Height',
                        value: '${p.height.toStringAsFixed(0)}',
                        unit: 'cm',
                      ),
                      _MetricTile(
                        label: 'Weight',
                        value: '${p.weight.toStringAsFixed(0)}',
                        unit: 'kg',
                      ),
                      _MetricTile(label: 'Gender', value: p.gender, unit: ''),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Daily Targets',
                  child: Column(
                    children: [
                      _TargetRow(
                        emoji: '🔥',
                        label: 'Target Calories',
                        value: '${p.targetCalories.toStringAsFixed(0)} kcal',
                        bg: const Color(0xFFFEF3C7),
                      ),
                      _TargetRow(
                        emoji: '💪',
                        label: 'Protein',
                        value: '${p.proteinGrams.toStringAsFixed(0)} g',
                        bg: const Color(0xFFECFDF5),
                      ),
                      _TargetRow(
                        emoji: '🥑',
                        label: 'Fat',
                        value: '${p.fatGrams.toStringAsFixed(0)} g',
                        bg: const Color(0xFFFFF7ED),
                      ),
                      _TargetRow(
                        emoji: '🌾',
                        label: 'Carbs',
                        value: '${p.carbGrams.toStringAsFixed(0)} g',
                        bg: const Color(0xFFEFF6FF),
                      ),
                      _TargetRow(
                        emoji: '🥦',
                        label: 'Fiber',
                        value: '${p.fiberGrams.toStringAsFixed(0)} g',
                        bg: const Color(0xFFF5F3FF),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Plan Details',
                  child: Column(
                    children: [
                      _TargetRow(
                        emoji: '🌍',
                        label: 'Cuisines',
                        value: p.cuisinesDisplay,
                        bg: const Color(0xFFF0FDF9),
                      ),
                      _TargetRow(
                        emoji: '🏃',
                        label: 'Activity Level',
                        value: p.activityLevel,
                        bg: const Color(0xFFF0FDF9),
                      ),
                      _TargetRow(
                        emoji: '🔥',
                        label: 'BMR',
                        value: '${p.bmr.toStringAsFixed(0)} kcal',
                        bg: const Color(0xFFF0FDF9),
                      ),
                      _TargetRow(
                        emoji: '⚖️',
                        label: 'Maintenance',
                        value:
                            '${p.maintenanceCalories.toStringAsFixed(0)} kcal',
                        bg: const Color(0xFFF0FDF9),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MetricsScreen(),
                        ),
                      ).then((_) => _load());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.teal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _resetProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFEE2E2),
                      foregroundColor: AppTheme.accentRed,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Reset Profile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _prefLabel(String pref) {
    switch (pref) {
      case 'grocery':
        return '🛒 Cook at Home';
      case 'premade':
        return '🍱 Order Premade';
      case 'hellofresh':
        return '📦 HelloFresh Kit';
      default:
        return '🛒 Cook at Home';
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.tealMid,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textMid,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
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
    );
  }
}

class _TargetRow extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color bg;

  const _TargetRow({
    required this.emoji,
    required this.label,
    required this.value,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.teal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}