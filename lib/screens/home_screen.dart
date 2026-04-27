import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:lightfood/providers/app_state_provider.dart';
import 'package:lightfood/models/meal_record.dart';
import 'package:lightfood/widgets/calorie_progress_card.dart';
import 'package:lightfood/widgets/macro_nutrient_card.dart';
import 'package:lightfood/widgets/meal_type_card.dart';
import 'package:lightfood/screens/add_meal_screen.dart';
import 'package:lightfood/screens/food_library_screen.dart';
import 'package:lightfood/screens/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const _DailySummaryScreen(),
    const FoodLibraryScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '今日',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: '食材库',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '设置',
          ),
        ],
      ),
    );
  }
}

class _DailySummaryScreen extends StatefulWidget {
  const _DailySummaryScreen();

  @override
  State<_DailySummaryScreen> createState() => _DailySummaryScreenState();
}

class _DailySummaryScreenState extends State<_DailySummaryScreen> {
  Future<void>? _initialLoad;

  @override
  void initState() {
    super.initState();
    _initialLoad = _loadData();
  }

  Future<void> _loadData() async {
    final provider = Provider.of<AppStateProvider>(context, listen: false);
    await provider.loadTodayRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('轻食'),
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: _initialLoad,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          return Consumer<AppStateProvider>(
            builder: (context, provider, child) {
              final summary = provider.todaySummary;
              final deficit = summary.getCalorieDeficit(provider.userProfile);

              if (!provider.isProfileSet) {
                return _buildSetupProfileCard(context);
              }

              return RefreshIndicator(
                onRefresh: () => provider.loadTodayRecords(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      _buildDateSelector(context, provider),
                      CalorieProgressCard(
                        deficit: deficit,
                        totalCalories: summary.totalCalories,
                        profile: provider.userProfile,
                      ),
                      MacroNutrientCard(
                        macroRatio: summary.macroRatio,
                        totalCalories: summary.totalCalories,
                        totalProtein: summary.totalProtein,
                        totalCarbs: summary.totalCarbs,
                        totalFat: summary.totalFat,
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          '今日餐食',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      ...MealType.values.map((type) {
                        final records = summary.recordsByMealType[type] ?? [];
                        return MealTypeCard(
                          mealType: type,
                          calories: summary.getCaloriesByMealType(type),
                          records: records.isEmpty ? null : records,
                          onTap: () => _navigateToAddMeal(context, provider, type),
                        );
                      }),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSetupProfileCard(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  '请先设置个人信息',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  '我们需要您的身高、体重等信息来计算您的基础代谢率和每日热量目标。',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('去设置'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, AppStateProvider provider) {
    final isToday = _isSameDay(provider.selectedDate, DateTime.now());
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              final newDate = provider.selectedDate.subtract(const Duration(days: 1));
              provider.selectDate(newDate);
            },
            icon: const Icon(Icons.chevron_left),
          ),
          Column(
            children: [
              Text(
                DateFormat('yyyy年MM月dd日').format(provider.selectedDate),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (isToday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '今天',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
            ],
          ),
          IconButton(
            onPressed: _isSameDay(provider.selectedDate, DateTime.now())
                ? null
                : () {
                    final newDate = provider.selectedDate.add(const Duration(days: 1));
                    provider.selectDate(newDate);
                  },
            icon: Icon(
              Icons.chevron_right,
              color: _isSameDay(provider.selectedDate, DateTime.now())
                  ? Colors.grey
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _navigateToAddMeal(BuildContext context, AppStateProvider provider, MealType type) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddMealScreen(
          mealType: type,
          selectedDate: provider.selectedDate,
        ),
      ),
    );
  }
}
