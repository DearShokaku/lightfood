enum Gender {
  male,
  female,
}

extension GenderExtension on Gender {
  String get displayName {
    switch (this) {
      case Gender.male:
        return '男';
      case Gender.female:
        return '女';
    }
  }
}

enum ActivityLevel {
  sedentary,
  lightlyActive,
  moderatelyActive,
  veryActive,
  extraActive,
}

extension ActivityLevelExtension on ActivityLevel {
  String get displayName {
    switch (this) {
      case ActivityLevel.sedentary:
        return '久坐不动';
      case ActivityLevel.lightlyActive:
        return '轻度活动';
      case ActivityLevel.moderatelyActive:
        return '中度活动';
      case ActivityLevel.veryActive:
        return '高度活动';
      case ActivityLevel.extraActive:
        return '极高活动';
    }
  }

  String get description {
    switch (this) {
      case ActivityLevel.sedentary:
        return '几乎不运动';
      case ActivityLevel.lightlyActive:
        return '每周运动1-3天';
      case ActivityLevel.moderatelyActive:
        return '每周运动3-5天';
      case ActivityLevel.veryActive:
        return '每周运动6-7天';
      case ActivityLevel.extraActive:
        return '体力劳动或高强度训练';
    }
  }

  double get multiplier {
    switch (this) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.lightlyActive:
        return 1.375;
      case ActivityLevel.moderatelyActive:
        return 1.55;
      case ActivityLevel.veryActive:
        return 1.725;
      case ActivityLevel.extraActive:
        return 1.9;
    }
  }
}

enum GoalType {
  lose,
  maintain,
  gain,
}

extension GoalTypeExtension on GoalType {
  String get displayName {
    switch (this) {
      case GoalType.lose:
        return '减重';
      case GoalType.maintain:
        return '保持';
      case GoalType.gain:
        return '增重';
    }
  }

  double get calorieModifier {
    switch (this) {
      case GoalType.lose:
        return -500;
      case GoalType.maintain:
        return 0;
      case GoalType.gain:
        return 300;
    }
  }
}

class UserProfile {
  final int? id;
  final Gender gender;
  final int age;
  final double heightInCm;
  final double weightInKg;
  final ActivityLevel activityLevel;
  final GoalType goal;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfile({
    this.id,
    required this.gender,
    required this.age,
    required this.heightInCm,
    required this.weightInKg,
    required this.activityLevel,
    required this.goal,
    this.createdAt,
    this.updatedAt,
  });

  double calculateBMR() {
    if (gender == Gender.male) {
      return 88.362 + (13.397 * weightInKg) + (4.799 * heightInCm) - (5.677 * age);
    } else {
      return 447.593 + (9.247 * weightInKg) + (3.098 * heightInCm) - (4.330 * age);
    }
  }

  double calculateTDEE() {
    return calculateBMR() * activityLevel.multiplier;
  }

  double calculateDailyCalorieGoal() {
    return calculateTDEE() + goal.calorieModifier;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gender': gender.index,
      'age': age,
      'heightInCm': heightInCm,
      'weightInKg': weightInKg,
      'activityLevel': activityLevel.index,
      'goal': goal.index,
      'createdAt': createdAt?.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as int?,
      gender: Gender.values[map['gender'] as int],
      age: map['age'] as int,
      heightInCm: (map['heightInCm'] as num).toDouble(),
      weightInKg: (map['weightInKg'] as num).toDouble(),
      activityLevel: ActivityLevel.values[map['activityLevel'] as int],
      goal: GoalType.values[map['goal'] as int],
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int)
          : null,
    );
  }

  UserProfile copyWith({
    int? id,
    Gender? gender,
    int? age,
    double? heightInCm,
    double? weightInKg,
    ActivityLevel? activityLevel,
    GoalType? goal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      heightInCm: heightInCm ?? this.heightInCm,
      weightInKg: weightInKg ?? this.weightInKg,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
