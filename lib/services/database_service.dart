import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:lightfood/models/food.dart';
import 'package:lightfood/models/meal_record.dart';
import 'package:lightfood/models/user_profile.dart';
import 'package:lightfood/data/default_foods.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  static Database? _database;

  DatabaseService._internal();

  factory DatabaseService() => instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'lightfood.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE foods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT,
        caloriesPer100g REAL NOT NULL,
        proteinPer100g REAL NOT NULL,
        carbsPer100g REAL NOT NULL,
        fatPer100g REAL NOT NULL,
        fiberPer100g REAL,
        isCustom INTEGER NOT NULL DEFAULT 0,
        createdAt INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE meal_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        foodId INTEGER NOT NULL,
        mealType INTEGER NOT NULL,
        weightInGrams REAL NOT NULL,
        date INTEGER NOT NULL,
        createdAt INTEGER,
        FOREIGN KEY (foodId) REFERENCES foods (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE user_profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        gender INTEGER NOT NULL,
        age INTEGER NOT NULL,
        heightInCm REAL NOT NULL,
        weightInKg REAL NOT NULL,
        activityLevel INTEGER NOT NULL,
        goal INTEGER NOT NULL,
        createdAt INTEGER,
        updatedAt INTEGER
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_meal_records_date ON meal_records(date)
    ''');

    await db.execute('''
      CREATE INDEX idx_foods_name ON foods(name)
    ''');

    await _insertDefaultFoods(db);
  }

  Future<void> _insertDefaultFoods(Database db) async {
    final batch = db.batch();
    for (final food in defaultFoods) {
      batch.insert('foods', food.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<void> initialize() async {
    await database;
  }

  Future<List<Food>> getAllFoods() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'foods',
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Food.fromMap(maps[i]));
  }

  Future<List<Food>> searchFoods(String query) async {
    if (query.isEmpty) return getAllFoods();
    
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'foods',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Food.fromMap(maps[i]));
  }

  Future<Food?> getFoodById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'foods',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Food.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertFood(Food food) async {
    final db = await database;
    return await db.insert(
      'foods',
      food.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateFood(Food food) async {
    final db = await database;
    return await db.update(
      'foods',
      food.toMap(),
      where: 'id = ?',
      whereArgs: [food.id],
    );
  }

  Future<int> deleteFood(int id) async {
    final db = await database;
    return await db.delete(
      'foods',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertMealRecord(MealRecord record) async {
    final db = await database;
    final map = record.toMap()..remove('id');
    return await db.insert(
      'meal_records',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateMealRecord(MealRecord record) async {
    final db = await database;
    return await db.update(
      'meal_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteMealRecord(int id) async {
    final db = await database;
    return await db.delete(
      'meal_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<MealRecord>> getMealRecordsByDate(DateTime date) async {
    final db = await database;
    
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
    
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT mr.*, f.* 
      FROM meal_records mr
      JOIN foods f ON mr.foodId = f.id
      WHERE mr.date >= ? AND mr.date <= ?
      ORDER BY mr.createdAt ASC
    ''', [
      startOfDay.millisecondsSinceEpoch,
      endOfDay.millisecondsSinceEpoch,
    ]);

    return maps.map((map) {
      final foodMap = <String, dynamic>{};
      final recordMap = <String, dynamic>{};
      
      for (final entry in map.entries) {
        if (entry.key.startsWith('f_')) {
          foodMap[entry.key.substring(2)] = entry.value;
        } else {
          recordMap[entry.key] = entry.value;
        }
      }
      
      final food = Food(
        id: map['id'] as int?,
        name: map['name'] as String,
        category: map['category'] as String?,
        caloriesPer100g: (map['caloriesPer100g'] as num).toDouble(),
        proteinPer100g: (map['proteinPer100g'] as num).toDouble(),
        carbsPer100g: (map['carbsPer100g'] as num).toDouble(),
        fatPer100g: (map['fatPer100g'] as num).toDouble(),
        fiberPer100g: map['fiberPer100g'] != null
            ? (map['fiberPer100g'] as num).toDouble()
            : null,
        isCustom: (map['isCustom'] as int) == 1,
        createdAt: map['createdAt'] != null
            ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
            : null,
      );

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
    }).toList();
  }

  Future<UserProfile?> getLatestUserProfile() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'user_profiles',
      orderBy: 'updatedAt DESC, createdAt DESC',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return UserProfile.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertUserProfile(UserProfile profile) async {
    final db = await database;
    final now = DateTime.now();
    final map = profile.toMap()
      ..remove('id')
      ..['createdAt'] = now.millisecondsSinceEpoch
      ..['updatedAt'] = now.millisecondsSinceEpoch;
    return await db.insert(
      'user_profiles',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateUserProfile(UserProfile profile) async {
    final db = await database;
    final now = DateTime.now();
    final map = profile.toMap()..['updatedAt'] = now.millisecondsSinceEpoch;
    return await db.update(
      'user_profiles',
      map,
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
