import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'widgets.dart';
import 'meal_data.dart';

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  int _tabIndex = 0; // 0=pantry, 1=grocery
  String _filterCategory = 'All';

  late List<PantryItem> _pantryItems;
  late List<GroceryItem> _groceryItems;

  @override
  void initState() {
    super.initState();
    _pantryItems = getDefaultPantryItems();
    _groceryItems = getDefaultGroceryList();
  }

  List<String> get _categories {
    final cats = _pantryItems.map((i) => i.category).toSet().toList();
    cats.sort();
    return ['All', ...cats];
  }

  List<PantryItem> get _filtered =>
      _filterCategory == 'All' ? _pantryItems : _pantryItems.where((i) => i.category == _filterCategory).toList();

  List<PantryItem> get _lowItems => _pantryItems.where((i) => i.isLow).toList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Header ────────────────────────────────────────────────────────────
        GradientHeader(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pantry',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 2, bottom: 14),
                  child: Text(
                    'Auto-tracked from your meals',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ),
                PillToggle(
                  options: const ['🗄️  Pantry', '🛒  Grocery List'],
                  selected: _tabIndex,
                  onChanged: (i) => setState(() => _tabIndex = i),
                ),
              ],
            ),
          ),
        ),

        // ── Body ──────────────────────────────────────────────────────────────
        Expanded(
          child: _tabIndex == 0 ? _buildPantry() : _buildGroceryList(),
        ),
      ],
    );
  }

  Widget _buildPantry() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Low stock alert
          if (_lowItems.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.accent, width: 1.5),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('⚠️', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Running low on ${_lowItems.length} items',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF92400E)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _lowItems.map((i) => i.name).join(', '),
                          style: const TextStyle(fontSize: 12, color: Color(0xFFB45309)),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => setState(() => _tabIndex = 1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.accent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Auto-add to grocery list',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Category filter chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = _categories[i];
                final isSelected = cat == _filterCategory;
                return GestureDetector(
                  onTap: () => setState(() => _filterCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.teal : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      cat,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : AppTheme.textMid,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Items
          ..._filtered.map((item) => _PantryItemCard(item: item)),
        ],
      ),
    );
  }

  Widget _buildGroceryList() {
    final unchecked = _groceryItems.where((i) => !i.checked).length;
    final total = _groceryItems.fold<double>(
      0,
      (s, i) => s + double.tryParse(i.price.replaceAll('\$', '').trim())!,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Auto-generated info banner
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.tealLight, width: 1.5),
            ),
            child: Row(
              children: [
                const Text('🤖', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Auto-generated for this week', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.teal)),
                      Text('$unchecked items remaining · Est. \$${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: AppTheme.textMid)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Grocery items
          ..._groceryItems.asMap().entries.map((e) => _GroceryItemCard(
            item: e.value,
            onToggle: () => setState(() => _groceryItems[e.key].checked = !_groceryItems[e.key].checked),
          )),

          const SizedBox(height: 16),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('🛒  Order Online', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF1F5F9),
                    foregroundColor: AppTheme.textDark,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('📍  Nearby Stores', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PantryItemCard extends StatelessWidget {
  final PantryItem item;

  const _PantryItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: item.isLow ? const Color(0xFFFCA5A5) : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: const [BoxShadow(color: Color(0x07000000), blurRadius: 10, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                    Text(
                      '${item.amount % 1 == 0 ? item.amount.toInt() : item.amount} ${item.unit}',
                      style: const TextStyle(fontSize: 13, color: AppTheme.textMid),
                    ),
                  ],
                ),
                Text(
                  '${item.category} · Exp: ${item.expiry}',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMid),
                ),
                const SizedBox(height: 6),
                StockBar(percentage: item.percentage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroceryItemCard extends StatelessWidget {
  final GroceryItem item;
  final VoidCallback onToggle;

  const _GroceryItemCard({required this.item, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: item.checked ? 0.55 : 1.0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Color(0x07000000), blurRadius: 10, offset: Offset(0, 2))],
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.checked ? AppTheme.tealMid : Colors.transparent,
                  border: Border.all(
                    color: item.checked ? AppTheme.tealMid : const Color(0xFFD1D5DB),
                    width: 2.5,
                  ),
                ),
                child: item.checked
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                        decoration: item.checked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text('${item.amount} · ${item.store}', style: const TextStyle(fontSize: 12, color: AppTheme.textMid)),
                  ],
                ),
              ),
              Text(
                item.price,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.teal),
              ),
            ],
          ),
        ),
      ),
    );
  }
}