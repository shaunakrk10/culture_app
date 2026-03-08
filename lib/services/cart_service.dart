import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cart_models.dart';
import '../updated_api_service.dart';

class CartService {
  Future<CartResponse> buildCartFromMeals(List<String> mealNames) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/api/cart'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'meal_names': mealNames}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to build cart: ${response.body}');
    }

    return CartResponse.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<CartResponse> addSingleMeal(String mealName) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/api/cart/add-meal'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'meal_name': mealName}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to add meal: ${response.body}');
    }

    return CartResponse.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}