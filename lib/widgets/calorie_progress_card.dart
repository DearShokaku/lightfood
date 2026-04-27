import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lightfood/models/daily_summary.dart';
import 'package:lightfood/models/user_profile.dart';

class CalorieProgressCard extends StatelessWidget {
  final CalorieDeficit? deficit;
  final double totalCalories;
  final UserProfile? profile;

  const CalorieProgressCard({
    super.key,
    required this.deficit,
    required this.totalCalories,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '今日热量',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('yyyy年MM月dd日').format(DateTime.now()),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
                Icon(
                  Icons.local_fire_department,
                  color: colorScheme.primary,
                  size: 32,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildProgressSection(context),
            if (deficit != null) ...[
              const SizedBox(height: 16),
              _buildDeficitSection(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final consumed = totalCalories;
    final goal = deficit?.goalCalories ?? 2000;
    final percentage = (consumed / goal).clamp(0.0, 1.0);
    final remaining = goal - consumed;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${NumberFormat('#,##0').format(consumed)} kcal',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                ),
                Text(
                  '已摄入',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${NumberFormat('#,##0').format(goal)} kcal',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '目标',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: percentage,
            minHeight: 12,
            backgroundColor: colorScheme.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(
              percentage > 1.0 ? Colors.red : colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              remaining >= 0
                  ? '还可摄入 ${NumberFormat('#,##0').format(remaining)} kcal'
                  : '已超 ${NumberFormat('#,##0').format(remaining.abs())} kcal',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: remaining >= 0 ? Colors.grey : Colors.red,
                  ),
            ),
            Text(
              '${(percentage * 100).toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeficitSection(BuildContext context) {
    final deficitValue = deficit!.deficit;
    final isPositive = deficitValue > 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isPositive
            ? Colors.green.withOpacity(0.1)
            : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isPositive ? Icons.trending_down : Icons.trending_up,
            color: isPositive ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPositive ? '热量缺口' : '热量超标',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: isPositive ? Colors.green : Colors.orange,
                      ),
                ),
                Text(
                  isPositive
                      ? '今日缺口 ${NumberFormat('#,##0').format(deficitValue)} kcal，坚持就是胜利！'
                      : '今日超标 ${NumberFormat('#,##0').format(deficitValue.abs())} kcal，明天继续加油！',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
