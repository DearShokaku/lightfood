import 'package:lightfood/models/meal_record.dart';
import 'package:lightfood/models/user_profile.dart';

class DailySummary {
  final DateTime date;
  final List<MealRecord> records;

  const DailySummary({
    required this.date,
    required this.records,
  });

  double get totalCalories {
    return records.fold(0, (sum, record) => sum + record.calories);
  }

  double get totalProtein {
    return records.fold(0, (sum, record) => sum + record.protein);
  }

  double get totalCarbs {
    return records.fold(0, (sum, record) => sum + record.carbs);
  }

  double get totalFat {
    return records.fold(0, (sum, record) => sum + record.fat);
  }

  double get caloriePercentage {
    return totalCarbs * 4 + totalProtein * 4 + totalFat * 9;
  }

  MacroRatio get macroRatio {
    final totalMacroCalories = totalCarbs * 4 + totalProtein * 4 + totalFat * 9;
    if (totalMacroCalories == 0) {
      return const MacroRatio(
        carbsPercentage: 0,
        proteinPercentage: 0,
        fatPercentage: 0,
      );
    }

    return MacroRatio(
      carbsPercentage: (totalCarbs * 4 / totalMacroCalories) * 100,
      proteinPercentage: (totalProtein * 4 / totalMacroCalories) * 100,
      fatPercentage: (totalFat * 9 / totalMacroCalories) * 100,
    );
  }

  Map<MealType, List<MealRecord>> get recordsByMealType {
    final Map<MealType, List<MealRecord>> result = {};
    for (final record in records) {
      result.putIfAbsent(record.mealType, () => []).add(record);
    }
    return result;
  }

  double getCaloriesByMealType(MealType type) {
    final records = recordsByMealType[type];
    if (records == null || records.isEmpty) return 0.0;
    return records.fold(0.0, (sum, r) => sum + r.calories);
  }

  CalorieDeficit? getCalorieDeficit(UserProfile? profile) {
    if (profile == null) return null;
    
    final goalCalories = profile.calculateDailyCalorieGoal();
    final deficit = goalCalories - totalCalories;
    
    return CalorieDeficit(
      consumedCalories: totalCalories,
      goalCalories: goalCalories,
      deficit: deficit,
      percentage: (totalCalories / goalCalories) * 100,
    );
  }
}

class MacroRatio {
  final double carbsPercentage;
  final double proteinPercentage;
  final double fatPercentage;

  const MacroRatio({
    required this.carbsPercentage,
    required this.proteinPercentage,
    required this.fatPercentage,
  });
}

class CalorieDeficit {
  final double consumedCalories;
  final double goalCalories;
  final double deficit;
  final double percentage;

  const CalorieDeficit({
    required this.consumedCalories,
    required this.goalCalories,
    required this.deficit,
    required this.percentage,
  });

  bool get isOnTrack => percentage <= 100;
  bool get isOverGoal => percentage > 100;
  double get remaining => goalCalories - consumedCalories;
}
