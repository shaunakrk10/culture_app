import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'models/cart_models.dart';

class CartScreen extends StatelessWidget {
  final CartResponse cart;

  const CartScreen({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingredient Cart'),
        backgroundColor: AppTheme.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ...cart.items.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.cardDecoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Quantity: ${item.quantity} ${item.unit}'),
                  Text('Unit price: \$${item.unitPriceUsd.toStringAsFixed(2)}'),
                  Text('Total: \$${item.totalPriceUsd.toStringAsFixed(2)}'),
                ],
              ),
            ),
          ),
          if (cart.missingMeals.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Missing meals: ${cart.missingMeals.join(", ")}',
              style: const TextStyle(
                color: AppTheme.accentRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: AppTheme.cardDecoration,
            child: Text(
              'Estimated Total: \$${cart.totalUsd.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}