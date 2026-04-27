import 'package:lightfood/models/food.dart';
import 'package:lightfood/models/meal_record.dart';
import 'package:lightfood/models/user_profile.dart';

abstract class StorageService {
  Future<void> initialize();
  
  Future<List<Food>> getAllFoods();
  Future<List<Food>> searchFoods(String query);
  Future<Food?> getFoodById(int id);
  Future<int> insertFood(Food food);
  Future<int> updateFood(Food food);
  Future<int> deleteFood(int id);
  
  Future<int> insertMealRecord(MealRecord record);
  Future<int> updateMealRecord(MealRecord record);
  Future<int> deleteMealRecord(int id);
  Future<List<MealRecord>> getMealRecordsByDate(DateTime date);
  
  Future<UserProfile?> getLatestUserProfile();
  Future<int> insertUserProfile(UserProfile profile);
  Future<int> updateUserProfile(UserProfile profile);
  
  Future<void> close();
}
