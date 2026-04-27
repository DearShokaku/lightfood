import 'package:flutter/material.dart';
import 'package:lightfood/models/food.dart';

class FoodCard extends StatelessWidget {
  final Food food;
  final VoidCallback? onTap;
  final bool showCalories;

  const FoodCard({
    super.key,
    required this.food,
    this.onTap,
    this.showCalories = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getCategoryColor(food.category),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getCategoryIcon(food.category),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 2),
                    if (food.category != null)
                      Text(
                        food.category!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                  ],
                ),
              ),
              if (showCalories) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${food.caloriesPer100g.toStringAsFixed(0)} kcal',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                    ),
                    Text(
                      '/ 100g',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              ],
              if (onTap != null) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String? category) {
    switch (category) {
      case '主食':
        return Icons.rice_bowl;
      case '肉类':
        return Icons.lunch_dining;
      case '海鲜':
        return Icons.set_meal;
      case '蛋类':
        return Icons.egg;
      case '奶制品':
        return Icons.local_drink;
      case '豆制品':
        return Icons.grass;
      case '蔬菜':
        return Icons.eco;
      case '水果':
        return Icons.apple;
      case '坚果':
        return Icons.park;
      case '油脂':
        return Icons.oil_barrel;
      case '零食':
        return Icons.cookie;
      case '饮料':
        return Icons.liquor;
      default:
        return Icons.restaurant;
    }
  }

  Color _getCategoryColor(String? category) {
    switch (category) {
      case '主食':
        return Colors.amber;
      case '肉类':
        return Colors.red;
      case '海鲜':
        return Colors.blue;
      case '蛋类':
        return Colors.orange;
      case '奶制品':
        return Colors.cyan;
      case '豆制品':
        return Colors.green;
      case '蔬菜':
        return Colors.teal;
      case '水果':
        return Colors.pink;
      case '坚果':
        return Colors.brown;
      case '油脂':
        return Colors.yellow;
      case '零食':
        return Colors.purple;
      case '饮料':
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }
}
