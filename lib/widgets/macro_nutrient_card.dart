import 'package:flutter/material.dart';
import 'package:lightfood/models/daily_summary.dart';

class MacroNutrientCard extends StatelessWidget {
  final MacroRatio macroRatio;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;

  const MacroNutrientCard({
    super.key,
    required this.macroRatio,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.pie_chart,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  '宏量营养素',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMacroBar(context),
            const SizedBox(height: 16),
            _buildMacroDetails(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroBar(BuildContext context) {
    final total = macroRatio.carbsPercentage +
        macroRatio.proteinPercentage +
        macroRatio.fatPercentage;
    
    if (total == 0) {
      return Container(
        height: 12,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(6),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          flex: macroRatio.carbsPercentage.round(),
          child: Container(
            height: 12,
            decoration: const BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(6),
                bottomLeft: Radius.circular(6),
              ),
            ),
          ),
        ),
        Expanded(
          flex: macroRatio.proteinPercentage.round(),
          child: Container(
            height: 12,
            color: Colors.green,
          ),
        ),
        Expanded(
          flex: macroRatio.fatPercentage.round(),
          child: Container(
            height: 12,
            decoration: const BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(6),
                bottomRight: Radius.circular(6),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMacroDetails(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildMacroItem(
          context,
          label: '碳水',
          value: totalCarbs,
          percentage: macroRatio.carbsPercentage,
          color: Colors.blue,
          unit: 'g',
        ),
        _buildMacroItem(
          context,
          label: '蛋白质',
          value: totalProtein,
          percentage: macroRatio.proteinPercentage,
          color: Colors.green,
          unit: 'g',
        ),
        _buildMacroItem(
          context,
          label: '脂肪',
          value: totalFat,
          percentage: macroRatio.fatPercentage,
          color: Colors.orange,
          unit: 'g',
        ),
      ],
    );
  }

  Widget _buildMacroItem(
    BuildContext context, {
    required String label,
    required double value,
    required double percentage,
    required Color color,
    required String unit,
  }) {
    return Column(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          '${value.toStringAsFixed(1)}$unit',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          '${percentage.toStringAsFixed(0)}%',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
      ],
    );
  }
}
