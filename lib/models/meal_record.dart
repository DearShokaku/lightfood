import 'package:flutter/material.dart';
import 'package:lightfood/models/food.dart';

enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
}

extension MealTypeExtension on MealType {
  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return '早餐';
      case MealType.lunch:
        return '午餐';
      case MealType.dinner:
        return '晚餐';
      case MealType.snack:
        return '加餐';
    }
  }

  IconData get icon {
    switch (this) {
      case MealType.breakfast:
        return Icons.breakfast_dining;
      case MealType.lunch:
        return Icons.lunch_dining;
      case MealType.dinner:
        return Icons.dinner_dining;
      case MealType.snack:
        return Icons.local_cafe;
    }
  }
}

class MealRecord {
  final int? id;
  final int foodId;
  final MealType mealType;
  final double weightInGrams;
  final DateTime date;
  final DateTime? createdAt;

  final Food? food;

  const MealRecord({
    this.id,
    required this.foodId,
    required this.mealType,
    required this.weightInGrams,
    required this.date,
    this.createdAt,
    this.food,
  });

  double get calories {
    if (food == null) return 0;
    return (food!.caloriesPer100g * weightInGrams) / 100;
  }

  double get protein {
    if (food == null) return 0;
    return (food!.proteinPer100g * weightInGrams) / 100;
  }

  double get carbs {
    if (food == null) return 0;
    return (food!.carbsPer100g * weightInGrams) / 100;
  }

  double get fat {
    if (food == null) return 0;
    return (food!.fatPer100g * weightInGrams) / 100;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'foodId': foodId,
      'mealType': mealType.index,
      'weightInGrams': weightInGrams,
      'date': date.millisecondsSinceEpoch,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }

  factory MealRecord.fromMap(
    Map<String, dynamic> map, {
    Food? food,
  }) {
    return MealRecord(
      id: map['id'] as int?,
      foodId: map['foodId'] as int,
      mealType: MealType.values[map['mealType'] as int],
      weightInGrams: (map['weightInGrams'] as num).toDouble(),
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
      food: food,
    );
  }

  MealRecord copyWith({
    int? id,
    int? foodId,
    MealType? mealType,
    double? weightInGrams,
    DateTime? date,
    DateTime? createdAt,
    Food? food,
  }) {
    return MealRecord(
      id: id ?? this.id,
      foodId: foodId ?? this.foodId,
      mealType: mealType ?? this.mealType,
      weightInGrams: weightInGrams ?? this.weightInGrams,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      food: food ?? this.food,
    );
  }
}
