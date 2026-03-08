import 'package:shared_preferences/shared_preferences.dart';

class DayStorage {
  static const String _dayKey = 'current_day_index';

  static Future<int> loadDayIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_dayKey) ?? 0;
  }

  static Future<void> saveDayIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dayKey, index % 7);
  }

  static Future<void> nextDay() async {
    final current = await loadDayIndex();
    await saveDayIndex((current + 1) % 7);
  }

  static Future<void> resetDay() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dayKey, 0);
  }
}