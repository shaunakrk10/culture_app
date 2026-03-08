import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_profile.dart';

class UserStorage {
  static const String _userProfileKey = 'user_profile';
  static const String _pantryKey = 'pantry_items';
  static const String _groceryKey = 'grocery_list';
  static const String _loggedMealsKey = 'logged_meals';

  // ── User Profile ────────────────────────────────────────────────────────────

  static Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userProfileKey, jsonEncode(profile.toMap()));
  }

  static Future<UserProfile?> loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_userProfileKey);
    if (json == null) return null;
    return UserProfile.fromMap(jsonDecode(json));
  }

  static Future<void> clearUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userProfileKey);
  }

  // ── Pantry ──────────────────────────────────────────────────────────────────

  static Future<void> savePantryItems(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pantryKey, jsonEncode(items));
  }

  static Future<List<Map<String, dynamic>>> loadPantryItems() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_pantryKey);
    if (json == null) return [];
    final List<dynamic> list = jsonDecode(json);
    return list.cast<Map<String, dynamic>>();
  }

  // ── Grocery List ────────────────────────────────────────────────────────────

  static Future<void> saveGroceryList(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_groceryKey, jsonEncode(items));
  }

  static Future<List<Map<String, dynamic>>> loadGroceryList() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_groceryKey);
    if (json == null) return [];
    final List<dynamic> list = jsonDecode(json);
    return list.cast<Map<String, dynamic>>();
  }

  // ── Logged Meals ────────────────────────────────────────────────────────────

  static Future<void> saveLoggedMeals(Map<String, dynamic> meals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_loggedMealsKey, jsonEncode(meals));
  }

  static Future<Map<String, dynamic>> loadLoggedMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_loggedMealsKey);
    if (json == null) return {};
    return Map<String, dynamic>.from(jsonDecode(json));
  }
}