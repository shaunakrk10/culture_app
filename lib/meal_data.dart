class MealItem {
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int fiber;
  final String emoji;
  final String mealType; // Breakfast, Lunch, Snack, Dinner
  final String day;

  const MealItem({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.emoji,
    required this.mealType,
    required this.day,
  });
}

class PantryItem {
  final String name;
  double amount;
  final double maxAmount;
  final String unit;
  final String emoji;
  final String category;
  final String expiry;

  PantryItem({
    required this.name,
    required this.amount,
    required this.maxAmount,
    required this.unit,
    required this.emoji,
    required this.category,
    required this.expiry,
  });

  bool get isLow => amount / maxAmount < 0.3;

  double get percentage => (amount / maxAmount).clamp(0.0, 1.0);

  Map<String, dynamic> toMap() => {
        'name': name,
        'amount': amount,
        'maxAmount': maxAmount,
        'unit': unit,
        'emoji': emoji,
        'category': category,
        'expiry': expiry,
      };

  factory PantryItem.fromMap(Map<String, dynamic> m) => PantryItem(
        name: m['name'],
        amount: (m['amount'] as num).toDouble(),
        maxAmount: (m['maxAmount'] as num).toDouble(),
        unit: m['unit'],
        emoji: m['emoji'],
        category: m['category'],
        expiry: m['expiry'],
      );
}

class GroceryItem {
  final String name;
  final String amount;
  final String store;
  final String price;
  bool checked;

  GroceryItem({
    required this.name,
    required this.amount,
    required this.store,
    required this.price,
    this.checked = false,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'amount': amount,
        'store': store,
        'price': price,
        'checked': checked,
      };

  factory GroceryItem.fromMap(Map<String, dynamic> m) => GroceryItem(
        name: m['name'],
        amount: m['amount'],
        store: m['store'],
        price: m['price'],
        checked: m['checked'] ?? false,
      );
}

// ── Static meal plan data ────────────────────────────────────────────────────

const List<String> kWeekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> kMealTypes = ['Breakfast', 'Lunch', 'Snack', 'Dinner'];

final Map<String, Map<String, MealItem>> kDemoMealPlan = {
  'Mon': {
    'Breakfast': MealItem(name: 'Masala Oats Upma', calories: 320, protein: 12, carbs: 48, fat: 8, fiber: 6, emoji: '🥣', mealType: 'Breakfast', day: 'Mon'),
    'Lunch': MealItem(name: 'Dal Tadka + Brown Rice', calories: 520, protein: 22, carbs: 78, fat: 10, fiber: 9, emoji: '🍛', mealType: 'Lunch', day: 'Mon'),
    'Snack': MealItem(name: 'Roasted Makhana', calories: 150, protein: 4, carbs: 22, fat: 3, fiber: 2, emoji: '🌾', mealType: 'Snack', day: 'Mon'),
    'Dinner': MealItem(name: 'Grilled Chicken + Sabzi', calories: 480, protein: 42, carbs: 28, fat: 14, fiber: 6, emoji: '🍗', mealType: 'Dinner', day: 'Mon'),
  },
  'Tue': {
    'Breakfast': MealItem(name: 'Moong Dal Chilla', calories: 280, protein: 16, carbs: 36, fat: 7, fiber: 5, emoji: '🫓', mealType: 'Breakfast', day: 'Tue'),
    'Lunch': MealItem(name: 'Rajma + Roti (2)', calories: 540, protein: 24, carbs: 82, fat: 9, fiber: 11, emoji: '🫘', mealType: 'Lunch', day: 'Tue'),
    'Snack': MealItem(name: 'Greek Yogurt + Honey', calories: 140, protein: 10, carbs: 18, fat: 2, fiber: 0, emoji: '🍯', mealType: 'Snack', day: 'Tue'),
    'Dinner': MealItem(name: 'Palak Paneer + Quinoa', calories: 490, protein: 28, carbs: 42, fat: 18, fiber: 7, emoji: '🧀', mealType: 'Dinner', day: 'Tue'),
  },
  'Wed': {
    'Breakfast': MealItem(name: 'Besan Cheela + Chutney', calories: 300, protein: 14, carbs: 38, fat: 9, fiber: 5, emoji: '🥞', mealType: 'Breakfast', day: 'Wed'),
    'Lunch': MealItem(name: 'Chicken Biryani (small)', calories: 560, protein: 32, carbs: 72, fat: 14, fiber: 4, emoji: '🍚', mealType: 'Lunch', day: 'Wed'),
    'Snack': MealItem(name: 'Apple + Almond Butter', calories: 160, protein: 4, carbs: 24, fat: 6, fiber: 4, emoji: '🍎', mealType: 'Snack', day: 'Wed'),
    'Dinner': MealItem(name: 'Tofu Stir-fry + Brown Rice', calories: 440, protein: 22, carbs: 56, fat: 12, fiber: 6, emoji: '🥢', mealType: 'Dinner', day: 'Wed'),
  },
  'Thu': {
    'Breakfast': MealItem(name: 'Masala Oats Upma', calories: 320, protein: 12, carbs: 48, fat: 8, fiber: 6, emoji: '🥣', mealType: 'Breakfast', day: 'Thu'),
    'Lunch': MealItem(name: 'Chole Bhature (1)', calories: 580, protein: 18, carbs: 88, fat: 16, fiber: 8, emoji: '🫔', mealType: 'Lunch', day: 'Thu'),
    'Snack': MealItem(name: 'Protein Smoothie', calories: 180, protein: 20, carbs: 16, fat: 4, fiber: 2, emoji: '🥤', mealType: 'Snack', day: 'Thu'),
    'Dinner': MealItem(name: 'Fish Curry + Roti (2)', calories: 500, protein: 38, carbs: 44, fat: 16, fiber: 5, emoji: '🐟', mealType: 'Dinner', day: 'Thu'),
  },
  'Fri': {
    'Breakfast': MealItem(name: 'Idli (3) + Sambar', calories: 290, protein: 10, carbs: 54, fat: 4, fiber: 6, emoji: '🫙', mealType: 'Breakfast', day: 'Fri'),
    'Lunch': MealItem(name: 'Egg Fried Rice', calories: 500, protein: 20, carbs: 68, fat: 14, fiber: 3, emoji: '🍳', mealType: 'Lunch', day: 'Fri'),
    'Snack': MealItem(name: 'Mixed Nuts', calories: 170, protein: 5, carbs: 8, fat: 14, fiber: 2, emoji: '🥜', mealType: 'Snack', day: 'Fri'),
    'Dinner': MealItem(name: 'Grilled Salmon + Veggies', calories: 460, protein: 44, carbs: 20, fat: 18, fiber: 7, emoji: '🐠', mealType: 'Dinner', day: 'Fri'),
  },
  'Sat': {
    'Breakfast': MealItem(name: 'Vegetable Poha', calories: 310, protein: 8, carbs: 56, fat: 7, fiber: 5, emoji: '🥗', mealType: 'Breakfast', day: 'Sat'),
    'Lunch': MealItem(name: 'Paneer Tikka Wrap', calories: 520, protein: 26, carbs: 60, fat: 18, fiber: 5, emoji: '🌯', mealType: 'Lunch', day: 'Sat'),
    'Snack': MealItem(name: 'Sprouts Chaat', calories: 130, protein: 8, carbs: 20, fat: 2, fiber: 5, emoji: '🌱', mealType: 'Snack', day: 'Sat'),
    'Dinner': MealItem(name: 'Mutton Curry + Naan', calories: 620, protein: 38, carbs: 52, fat: 24, fiber: 4, emoji: '🍖', mealType: 'Dinner', day: 'Sat'),
  },
  'Sun': {
    'Breakfast': MealItem(name: 'Rava Dosa + Chutney', calories: 330, protein: 9, carbs: 58, fat: 8, fiber: 4, emoji: '🫓', mealType: 'Breakfast', day: 'Sun'),
    'Lunch': MealItem(name: 'Dal Makhani + Rice', calories: 550, protein: 20, carbs: 80, fat: 14, fiber: 8, emoji: '🍲', mealType: 'Lunch', day: 'Sun'),
    'Snack': MealItem(name: 'Chai + Khakhra (2)', calories: 145, protein: 4, carbs: 26, fat: 3, fiber: 2, emoji: '🍵', mealType: 'Snack', day: 'Sun'),
    'Dinner': MealItem(name: 'Grilled Chicken Salad', calories: 380, protein: 40, carbs: 18, fat: 12, fiber: 9, emoji: '🥙', mealType: 'Dinner', day: 'Sun'),
  },
};

List<PantryItem> getDefaultPantryItems() => [
      PantryItem(name: 'Basmati Rice', amount: 800, maxAmount: 2000, unit: 'g', emoji: '🍚', category: 'Grains', expiry: 'Dec 2025'),
      PantryItem(name: 'Masoor Dal', amount: 240, maxAmount: 1000, unit: 'g', emoji: '🫘', category: 'Protein', expiry: 'Nov 2025'),
      PantryItem(name: 'Chicken Breast', amount: 450, maxAmount: 1000, unit: 'g', emoji: '🍗', category: 'Protein', expiry: 'Mar 10'),
      PantryItem(name: 'Paneer', amount: 80, maxAmount: 400, unit: 'g', emoji: '🧀', category: 'Dairy', expiry: 'Mar 9'),
      PantryItem(name: 'Spinach', amount: 300, maxAmount: 500, unit: 'g', emoji: '🥬', category: 'Vegetables', expiry: 'Mar 8'),
      PantryItem(name: 'Tomatoes', amount: 4, maxAmount: 10, unit: 'pcs', emoji: '🍅', category: 'Vegetables', expiry: 'Mar 10'),
      PantryItem(name: 'Onions', amount: 6, maxAmount: 12, unit: 'pcs', emoji: '🧅', category: 'Vegetables', expiry: 'Mar 20'),
      PantryItem(name: 'Greek Yogurt', amount: 200, maxAmount: 500, unit: 'g', emoji: '🍶', category: 'Dairy', expiry: 'Mar 9'),
      PantryItem(name: 'Oats', amount: 600, maxAmount: 1000, unit: 'g', emoji: '🌾', category: 'Grains', expiry: 'Jun 2025'),
      PantryItem(name: 'Almonds', amount: 120, maxAmount: 300, unit: 'g', emoji: '🥜', category: 'Nuts & Seeds', expiry: 'Aug 2025'),
      PantryItem(name: 'Olive Oil', amount: 350, maxAmount: 750, unit: 'ml', emoji: '🫙', category: 'Oils', expiry: 'Oct 2025'),
      PantryItem(name: 'Eggs', amount: 6, maxAmount: 12, unit: 'pcs', emoji: '🥚', category: 'Protein', expiry: 'Mar 12'),
    ];

List<GroceryItem> getDefaultGroceryList() => [
      GroceryItem(name: 'Masoor Dal', amount: '1 kg', store: 'Whole Foods', price: '\$3.49'),
      GroceryItem(name: 'Paneer', amount: '400 g', store: 'Indian Grocery', price: '\$4.99'),
      GroceryItem(name: 'Greek Yogurt', amount: '500 g', store: "Trader Joe's", price: '\$2.99', checked: true),
      GroceryItem(name: 'Eggs', amount: '12 pcs', store: 'Whole Foods', price: '\$4.29'),
      GroceryItem(name: 'Brown Rice', amount: '2 kg', store: 'Whole Foods', price: '\$5.99'),
      GroceryItem(name: 'Broccoli', amount: '500 g', store: "Trader Joe's", price: '\$2.49', checked: true),
    ];