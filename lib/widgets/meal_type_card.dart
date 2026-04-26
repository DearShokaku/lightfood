import 'package:flutter/material.dart';
import 'package:lightfood/models/meal_record.dart';

class MealTypeCard extends StatelessWidget {
  final MealType mealType;
  final double calories;
  final VoidCallback onTap;
  final List<MealRecord>? records;

  const MealTypeCard({
    super.key,
    required this.mealType,
    required this.calories,
    required this.onTap,
    this.records,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasRecords = records != null && records!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          mealType.icon,
                          color: colorScheme.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mealType.displayName,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            calories > 0
                                ? '${calories.toStringAsFixed(0)} kcal'
                                : '还未添加',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: calories > 0
                                      ? colorScheme.primary
                                      : Colors.grey,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Icon(
                    Icons.add_circle_outline,
                    color: colorScheme.primary,
                    size: 28,
                  ),
                ],
              ),
              if (hasRecords) ...[
                const SizedBox(height: 12),
                _buildRecordsList(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecordsList(BuildContext context) {
    return Column(
      children: records!.map((record) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 32,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.food?.name ?? '未知食物',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    Text(
                      '${record.weightInGrams.toStringAsFixed(0)}g · ${record.calories.toStringAsFixed(0)} kcal',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                '蛋白质 ${record.protein.toStringAsFixed(1)}g',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
