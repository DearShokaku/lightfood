import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lightfood/models/food.dart';
import 'package:lightfood/models/meal_record.dart';
import 'package:lightfood/models/user_profile.dart';
import 'package:lightfood/services/storage_service.dart';
import 'package:lightfood/data/default_foods.dart';

class WebStorageService implements StorageService {
  static const String _keyFoods = 'lightfood_foods';
  static const String _keyMealRecords = 'lightfood_meal_records';
  static const String _keyUserProfile = 'lightfood_user_profile';
  static const String _keyInitialized = 'lightfood_initialized';
  
  SharedPreferences? _prefs;
  List<Food> _foods = [];
  List<MealRecord> _mealRecords = [];
  UserProfile? _userProfile;
  int _nextFoodId = 1;
  int _nextMealRecordId = 1;

  @override
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    
    final isInitialized = _prefs!.getBool(_keyInitialized) ?? false;
    
    if (!isInitialized) {
      _foods = defaultFoods.asMap().map((i, food) {
        final newFood = food.copyWith(id: i + 1);
        _nextFoodId = i + 2;
        return MapEntry(i, newFood);
      }).values.toList();
      
      await _saveFoods();
      await _prefs!.setBool(_keyInitialized, true);
    } else {
      await _loadFoods();
      await _loadMealRecords();
      await _loadUserProfile();
    }
  }

  Future<void> _loadFoods() async {
    final jsonString = _prefs!.getString(_keyFoods);
    if (jsonString != null) {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      _foods = jsonList.map((json) => Food.fromMap(Map<String, dynamic>.from(json))).toList();
      if (_foods.isNotEmpty) {
        _nextFoodId = _foods.map((f) => f.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
      }
    }
  }

  Future<void> _saveFoods() async {
    final jsonList = _foods.map((food) => food.toMap()).toList();
    await _prefs!.setString(_keyFoods, jsonEncode(jsonList));
  }

  Future<void> _loadMealRecords() async {
    final jsonString = _prefs!.getString(_keyMealRecords);
    if (jsonString != null) {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      _mealRecords = jsonList.map((json) {
        final map = Map<String, dynamic>.from(json);
        return MealRecord(
          id: map['id'] as int?,
          foodId: map['foodId'] as int,
          mealType: MealType.values[map['mealType'] as int],
          weightInGrams: (map['weightInGrams'] as num).toDouble(),
          date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
          createdAt: map['createdAt'] != null
              ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
              : null,
          food: null,
        );
      }).toList();
      if (_mealRecords.isNotEmpty) {
        _nextMealRecordId = _mealRecords.map((r) => r.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
      }
    }
  }

  Future<void> _saveMealRecords() async {
    final jsonList = _mealRecords.map((record) {
      final map = record.toMap();
      map.remove('food');
      return map;
    }).toList();
    await _prefs!.setString(_keyMealRecords, jsonEncode(jsonList));
  }

  Future<void> _loadUserProfile() async {
    final jsonString = _prefs!.getString(_keyUserProfile);
    if (jsonString != null) {
      final json = jsonDecode(jsonString);
      _userProfile = UserProfile.fromMap(Map<String, dynamic>.from(json));
    }
  }

  Future<void> _saveUserProfile() async {
    if (_userProfile != null) {
      await _prefs!.setString(_keyUserProfile, jsonEncode(_userProfile!.toMap()));
    }
  }

  @override
  Future<List<Food>> getAllFoods() async {
    return List.unmodifiable(_foods);
  }

  @override
  Future<List<Food>> searchFoods(String query) async {
    if (query.isEmpty) return getAllFoods();
    return _foods
        .where((food) =>
            food.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<Food?> getFoodById(int id) async {
    try {
      return _foods.firstWhere((food) => food.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<int> insertFood(Food food) async {
    final newId = _nextFoodId++;
    final newFood = food.copyWith(
      id: newId,
      createdAt: DateTime.now(),
    );
    _foods.add(newFood);
    await _saveFoods();
    return newId;
  }

  @override
  Future<int> updateFood(Food food) async {
    final index = _foods.indexWhere((f) => f.id == food.id);
    if (index != -1) {
      _foods[index] = food;
      await _saveFoods();
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteFood(int id) async {
    final initialLength = _foods.length;
    _foods.removeWhere((food) => food.id == id);
    await _saveFoods();
    return initialLength - _foods.length;
  }

  @override
  Future<int> insertMealRecord(MealRecord record) async {
    final newId = _nextMealRecordId++;
    final newRecord = record.copyWith(
      id: newId,
      createdAt: DateTime.now(),
    );
    _mealRecords.add(newRecord);
    await _saveMealRecords();
    return newId;
  }

  @override
  Future<int> updateMealRecord(MealRecord record) async {
    final index = _mealRecords.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      _mealRecords[index] = record;
      await _saveMealRecords();
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteMealRecord(int id) async {
    final initialLength = _mealRecords.length;
    _mealRecords.removeWhere((record) => record.id == id);
    await _saveMealRecords();
    return initialLength - _mealRecords.length;
  }

  @override
  Future<List<MealRecord>> getMealRecordsByDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
    
    final records = _mealRecords.where((record) {
      return record.date.millisecondsSinceEpoch >= startOfDay.millisecondsSinceEpoch &&
          record.date.millisecondsSinceEpoch <= endOfDay.millisecondsSinceEpoch;
    }).toList();

    final foodsMap = <int, Food>{};
    for (final food in _foods) {
      if (food.id != null) {
        foodsMap[food.id!] = food;
      }
    }

    return records.map((record) {
      return record.copyWith(food: foodsMap[record.foodId]);
    }).toList();
  }

  @override
  Future<UserProfile?> getLatestUserProfile() async {
    return _userProfile;
  }

  @override
  Future<int> insertUserProfile(UserProfile profile) async {
    _userProfile = profile.copyWith(
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _saveUserProfile();
    return _userProfile?.id ?? 1;
  }

  @override
  Future<int> updateUserProfile(UserProfile profile) async {
    _userProfile = profile.copyWith(updatedAt: DateTime.now());
    await _saveUserProfile();
    return 1;
  }

  @override
  Future<void> close() async {
    // Web storage doesn't need to be closed
  }
}
