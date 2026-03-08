class CartItem {
  final String name;
  final double quantity;
  final String unit;
  final double unitPriceUsd;
  final double totalPriceUsd;

  CartItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.unitPriceUsd,
    required this.totalPriceUsd,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) {
      if (value == null) return 0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    return CartItem(
      name: json['name']?.toString() ?? '',
      quantity: toDouble(json['quantity']),
      unit: json['unit']?.toString() ?? '',
      unitPriceUsd: toDouble(json['unit_price_usd']),
      totalPriceUsd: toDouble(json['total_price_usd']),
    );
  }
}

class CartResponse {
  final List<CartItem> items;
  final double totalUsd;
  final List<String> missingMeals;

  CartResponse({
    required this.items,
    required this.totalUsd,
    required this.missingMeals,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    final cart = (json['cart'] as Map<String, dynamic>?) ?? {};
    final itemsJson = (cart['items'] as List?) ?? [];

    return CartResponse(
      items: itemsJson
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalUsd: (cart['total_usd'] as num?)?.toDouble() ?? 0,
      missingMeals: ((json['missing_meals'] as List?) ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}