import 'package:flutter/foundation.dart';
import 'package:lightfood/models/food.dart';
import 'package:lightfood/models/meal_record.dart';
import 'package:lightfood/models/user_profile.dart';
import 'package:lightfood/models/daily_summary.dart';
import 'package:lightfood/services/database_service.dart';

class AppStateProvider extends ChangeNotifier {
  final DatabaseService _databaseService;
  
  List<Food> _foods = [];
  List<MealRecord> _todayRecords = [];
  UserProfile? _userProfile;
  DateTime _selectedDate = DateTime.now();
  String _searchQuery = '';

  AppStateProvider({required DatabaseService databaseService})
      : _databaseService = databaseService {
    _initialize();
  }

  List<Food> get foods => _foods;
  List<MealRecord> get todayRecords => _todayRecords;
  UserProfile? get userProfile => _userProfile;
  DateTime get selectedDate => _selectedDate;
  String get searchQuery => _searchQuery;

  DailySummary get todaySummary {
    return DailySummary(
      date: _selectedDate,
      records: _todayRecords,
    );
  }

  List<Food> get filteredFoods {
    if (_searchQuery.isEmpty) {
      return _foods;
    }
    return _foods.where((food) {
      return food.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  bool get isProfileSet => _userProfile != null;

  Future<void> _initialize() async {
    await loadFoods();
    await loadUserProfile();
    await loadTodayRecords();
  }

  Future<void> loadFoods() async {
    _foods = await _databaseService.getAllFoods();
    notifyListeners();
  }

  Future<void> searchFoods(String query) async {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadUserProfile() async {
    _userProfile = await _databaseService.getLatestUserProfile();
    notifyListeners();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    if (_userProfile == null) {
      await _databaseService.insertUserProfile(profile);
    } else {
      profile = profile.copyWith(id: _userProfile!.id);
      await _databaseService.updateUserProfile(profile);
    }
    _userProfile = profile;
    notifyListeners();
  }

  Future<void> loadTodayRecords() async {
    _todayRecords = await _databaseService.getMealRecordsByDate(_selectedDate);
    notifyListeners();
  }

  Future<void> selectDate(DateTime date) async {
    _selectedDate = date;
    await loadTodayRecords();
  }

  Future<void> addMealRecord(MealRecord record) async {
    final id = await _databaseService.insertMealRecord(record);
    final food = await _databaseService.getFoodById(record.foodId);
    final newRecord = record.copyWith(id: id, food: food);
    _todayRecords = [..._todayRecords, newRecord];
    notifyListeners();
  }

  Future<void> updateMealRecord(MealRecord record) async {
    await _databaseService.updateMealRecord(record);
    final index = _todayRecords.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      final food = await _databaseService.getFoodById(record.foodId);
      _todayRecords[index] = record.copyWith(food: food);
      notifyListeners();
    }
  }

  Future<void> deleteMealRecord(int id) async {
    await _databaseService.deleteMealRecord(id);
    _todayRecords = _todayRecords.where((r) => r.id != id).toList();
    notifyListeners();
  }

  Future<void> addCustomFood(Food food) async {
    final id = await _databaseService.insertFood(food);
    _foods.add(food.copyWith(id: id));
    notifyListeners();
  }

  double getCaloriesByMealType(MealType type) {
    return _todayRecords
        .where((r) => r.mealType == type)
        .fold(0.0, (sum, r) => sum + r.calories);
  }
}
