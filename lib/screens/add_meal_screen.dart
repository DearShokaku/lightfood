import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lightfood/providers/app_state_provider.dart';
import 'package:lightfood/models/food.dart';
import 'package:lightfood/models/meal_record.dart';
import 'package:lightfood/widgets/food_card.dart';

class AddMealScreen extends StatefulWidget {
  final MealType mealType;
  final DateTime selectedDate;

  const AddMealScreen({
    super.key,
    required this.mealType,
    required this.selectedDate,
  });

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final TextEditingController _searchController = TextEditingController();
  Food? _selectedFood;
  double _weight = 100.0;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final provider = Provider.of<AppStateProvider>(context, listen: false);
    provider.searchFoods(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('添加${widget.mealType.displayName}'),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _selectedFood == null
                ? _buildFoodList()
                : _buildFoodDetail(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: '搜索食材...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    final provider = Provider.of<AppStateProvider>(context, listen: false);
                    provider.searchFoods('');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        ),
        onChanged: (value) {
          setState(() {
            _isSearching = value.isNotEmpty;
          });
        },
      ),
    );
  }

  Widget _buildFoodList() {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        final foods = provider.filteredFoods;
        
        if (foods.isEmpty && _isSearching) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  size: 48,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  '没有找到相关食材',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: foods.length,
          itemBuilder: (context, index) {
            final food = foods[index];
            return FoodCard(
              food: food,
              onTap: () {
                setState(() {
                  _selectedFood = food;
                  _weight = 100.0;
                });
              },
            );
          },
        );
      },
    );
  }

  Widget _buildFoodDetail() {
    final food = _selectedFood!;
    final calculatedCalories = (food.caloriesPer100g * _weight) / 100;
    final calculatedProtein = (food.proteinPer100g * _weight) / 100;
    final calculatedCarbs = (food.carbsPer100g * _weight) / 100;
    final calculatedFat = (food.fatPer100g * _weight) / 100;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedFood = null;
                  });
                },
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 8),
              Text(
                '选择重量',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.restaurant,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              food.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            if (food.category != null)
                              Text(
                                food.category!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey,
                                    ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '重量',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${_weight.toStringAsFixed(0)} g',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: _weight,
                    min: 10,
                    max: 500,
                    divisions: 49,
                    label: '${_weight.toStringAsFixed(0)}g',
                    onChanged: (value) {
                      setState(() {
                        _weight = value;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuickWeightButton(50),
                      _buildQuickWeightButton(100),
                      _buildQuickWeightButton(150),
                      _buildQuickWeightButton(200),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '营养计算',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNutrientItem(
                        '热量',
                        '${calculatedCalories.toStringAsFixed(0)} kcal',
                        Colors.orange,
                      ),
                      _buildNutrientItem(
                        '蛋白质',
                        '${calculatedProtein.toStringAsFixed(1)}g',
                        Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNutrientItem(
                        '碳水',
                        '${calculatedCarbs.toStringAsFixed(1)}g',
                        Colors.blue,
                      ),
                      _buildNutrientItem(
                        '脂肪',
                        '${calculatedFat.toStringAsFixed(1)}g',
                        Colors.yellow,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: () => _saveMealRecord(context),
              child: const Text(
                '添加到餐食',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickWeightButton(double weight) {
    final isSelected = _weight == weight;
    return OutlinedButton(
      onPressed: () {
        setState(() {
          _weight = weight;
        });
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.grey,
        ),
      ),
      child: Text('${weight.toStringAsFixed(0)}g'),
    );
  }

  Widget _buildNutrientItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  void _saveMealRecord(BuildContext context) async {
    if (_selectedFood == null) return;

    final provider = Provider.of<AppStateProvider>(context, listen: false);
    
    final record = MealRecord(
      foodId: _selectedFood!.id!,
      mealType: widget.mealType,
      weightInGrams: _weight,
      date: widget.selectedDate,
      createdAt: DateTime.now(),
    );

    await provider.addMealRecord(record);
    
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('已添加到${widget.mealType.displayName}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
