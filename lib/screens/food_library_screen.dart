import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lightfood/models/food.dart';
import 'package:lightfood/providers/app_state_provider.dart';
import 'package:lightfood/widgets/food_card.dart';

class FoodLibraryScreen extends StatefulWidget {
  const FoodLibraryScreen({super.key});

  @override
  State<FoodLibraryScreen> createState() => _FoodLibraryScreenState();
}

class _FoodLibraryScreenState extends State<FoodLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;

  final List<String> _categories = [
    '主食',
    '肉类',
    '海鲜',
    '蛋类',
    '奶制品',
    '豆制品',
    '蔬菜',
    '水果',
    '坚果',
    '油脂',
    '零食',
    '饮料',
  ];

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
        title: const Text('食材库'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddCustomFoodDialog(context),
            tooltip: '添加自定义食材',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildCategoryChips(),
          Expanded(
            child: _buildFoodList(),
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
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('全部'),
              selected: _selectedCategory == null,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = null;
                });
              },
            ),
          ),
          ..._categories.map((category) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category),
                selected: _selectedCategory == category,
                onSelected: (selected) {
                  setState(() {
                    _selectedCategory = selected ? category : null;
                  });
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFoodList() {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        var foods = provider.filteredFoods;
        
        if (_selectedCategory != null) {
          foods = foods.where((food) => food.category == _selectedCategory).toList();
        }

        if (foods.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.restaurant_outlined,
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  '没有找到食材',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _showAddCustomFoodDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('添加自定义食材'),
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
              onTap: () => _showFoodDetail(context, food),
            );
          },
        );
      },
    );
  }

  void _showFoodDetail(BuildContext context, Food food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => _FoodDetailSheet(
          food: food,
          scrollController: scrollController,
        ),
      ),
    );
  }

  void _showAddCustomFoodDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _AddCustomFoodDialog(),
    );
  }
}

class _FoodDetailSheet extends StatelessWidget {
  final Food food;
  final ScrollController scrollController;

  const _FoodDetailSheet({
    required this.food,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            food.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          if (food.category != null) ...[
            const SizedBox(height: 8),
            Text(
              food.category!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
          const SizedBox(height: 24),
          Expanded(
            child: ListView(
              controller: scrollController,
              children: [
                _buildNutrientRow(
                  context,
                  '热量',
                  '${food.caloriesPer100g.toStringAsFixed(0)} kcal',
                  Colors.orange,
                ),
                _buildNutrientRow(
                  context,
                  '蛋白质',
                  '${food.proteinPer100g.toStringAsFixed(1)} g',
                  Colors.green,
                ),
                _buildNutrientRow(
                  context,
                  '碳水化合物',
                  '${food.carbsPer100g.toStringAsFixed(1)} g',
                  Colors.blue,
                ),
                _buildNutrientRow(
                  context,
                  '脂肪',
                  '${food.fatPer100g.toStringAsFixed(1)} g',
                  Colors.yellow,
                ),
                if (food.fiberPer100g != null)
                  _buildNutrientRow(
                    context,
                    '膳食纤维',
                    '${food.fiberPer100g!.toStringAsFixed(1)} g',
                    Colors.brown,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '* 以上数据均为每100g可食用部分',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientRow(BuildContext context, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

class _AddCustomFoodDialog extends StatefulWidget {
  const _AddCustomFoodDialog();

  @override
  State<_AddCustomFoodDialog> createState() => _AddCustomFoodDialogState();
}

class _AddCustomFoodDialogState extends State<_AddCustomFoodDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  String? _selectedCategory;

  final List<String> _categories = [
    '主食', '肉类', '海鲜', '蛋类', '奶制品',
    '豆制品', '蔬菜', '水果', '坚果', '油脂',
    '零食', '饮料',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('添加自定义食材'),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '食材名称',
                hintText: '例如：鸡胸肉',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入食材名称';
                }
                return null;
              },
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: '分类',
              ),
              value: _selectedCategory,
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
            ),
            TextFormField(
              controller: _caloriesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '热量 (kcal/100g)',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入热量';
                }
                if (double.tryParse(value) == null) {
                  return '请输入有效数字';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _proteinController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '蛋白质 (g/100g)',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入蛋白质含量';
                }
                if (double.tryParse(value) == null) {
                  return '请输入有效数字';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _carbsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '碳水化合物 (g/100g)',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入碳水化合物含量';
                }
                if (double.tryParse(value) == null) {
                  return '请输入有效数字';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _fatController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '脂肪 (g/100g)',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入脂肪含量';
                }
                if (double.tryParse(value) == null) {
                  return '请输入有效数字';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => _saveFood(context),
          child: const Text('保存'),
        ),
      ],
    );
  }

  void _saveFood(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final food = Food(
      name: _nameController.text,
      category: _selectedCategory,
      caloriesPer100g: double.parse(_caloriesController.text),
      proteinPer100g: double.parse(_proteinController.text),
      carbsPer100g: double.parse(_carbsController.text),
      fatPer100g: double.parse(_fatController.text),
      isCustom: true,
      createdAt: DateTime.now(),
    );

    final provider = Provider.of<AppStateProvider>(context, listen: false);
    await provider.addCustomFood(food);

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('食材已添加')),
      );
    }
  }
}
