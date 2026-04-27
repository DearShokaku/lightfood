import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lightfood/providers/app_state_provider.dart';
import 'package:lightfood/models/user_profile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  
  Gender? _selectedGender;
  int? _age;
  double? _height;
  double? _weight;
  ActivityLevel? _selectedActivity;
  GoalType? _selectedGoal;

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadExistingProfile();
  }

  void _loadExistingProfile() {
    final provider = Provider.of<AppStateProvider>(context, listen: false);
    final profile = provider.userProfile;
    
    if (profile != null) {
      setState(() {
        _selectedGender = profile.gender;
        _age = profile.age;
        _height = profile.heightInCm;
        _weight = profile.weightInKg;
        _selectedActivity = profile.activityLevel;
        _selectedGoal = profile.goal;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: Consumer<AppStateProvider>(
        builder: (context, provider, child) {
          final profile = provider.userProfile;
          final hasProfile = profile != null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '个人信息',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '这些信息将用于计算您的基础代谢率(BMR)和每日热量目标',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
                const SizedBox(height: 24),
                if (hasProfile && !_isEditing) ...[
                  _buildProfileSummary(context, profile),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _isEditing = true;
                        });
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('修改信息'),
                    ),
                  ),
                ] else ...[
                  _buildProfileForm(context),
                ],
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                _buildAboutSection(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileSummary(BuildContext context, UserProfile profile) {
    final bmr = profile.calculateBMR();
    final tdee = profile.calculateTDEE();
    final dailyGoal = profile.calculateDailyCalorieGoal();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(
              context,
              '性别',
              profile.gender.displayName,
            ),
            _buildInfoRow(
              context,
              '年龄',
              '${profile.age} 岁',
            ),
            _buildInfoRow(
              context,
              '身高',
              '${profile.heightInCm.toStringAsFixed(0)} cm',
            ),
            _buildInfoRow(
              context,
              '体重',
              '${profile.weightInKg.toStringAsFixed(1)} kg',
            ),
            _buildInfoRow(
              context,
              '活动水平',
              profile.activityLevel.displayName,
            ),
            _buildInfoRow(
              context,
              '目标',
              profile.goal.displayName,
            ),
            const Divider(height: 32),
            Text(
              '计算结果',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildCalculationRow(
              context,
              '基础代谢率 (BMR)',
              '${bmr.toStringAsFixed(0)} kcal',
              '您在静息状态下的热量消耗',
            ),
            const SizedBox(height: 12),
            _buildCalculationRow(
              context,
              '每日总能量消耗 (TDEE)',
              '${tdee.toStringAsFixed(0)} kcal',
              '包含活动量的每日总消耗',
            ),
            const SizedBox(height: 12),
            _buildCalculationRow(
              context,
              '每日热量目标',
              '${dailyGoal.toStringAsFixed(0)} kcal',
              _getGoalDescription(profile.goal, dailyGoal - tdee),
              isPrimary: true,
            ),
          ],
        ),
      ),
    );
  }

  String _getGoalDescription(GoalType goal, double diff) {
    switch (goal) {
      case GoalType.lose:
        return '每日热量缺口 ${diff.abs().toStringAsFixed(0)} kcal，每周预计减重约 0.5kg';
      case GoalType.maintain:
        return '保持当前体重';
      case GoalType.gain:
        return '每日热量盈余 ${diff.toStringAsFixed(0)} kcal，每周预计增重约 0.3kg';
    }
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculationRow(
    BuildContext context,
    String title,
    String value,
    String description, {
    bool isPrimary = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isPrimary
            ? colorScheme.primaryContainer
            : colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isPrimary ? colorScheme.primary : null,
                    ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isPrimary ? colorScheme.primary : null,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '性别',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildGenderButton(Gender.male),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildGenderButton(Gender.female),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextFormField(
            decoration: const InputDecoration(
              labelText: '年龄',
              suffixText: '岁',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            initialValue: _age?.toString(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '请输入年龄';
              }
              final age = int.tryParse(value);
              if (age == null || age < 1 || age > 120) {
                return '请输入有效年龄';
              }
              return null;
            },
            onChanged: (value) {
              _age = int.tryParse(value);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(
              labelText: '身高',
              suffixText: 'cm',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            initialValue: _height?.toStringAsFixed(0),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '请输入身高';
              }
              final height = double.tryParse(value);
              if (height == null || height < 50 || height > 250) {
                return '请输入有效身高';
              }
              return null;
            },
            onChanged: (value) {
              _height = double.tryParse(value);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(
              labelText: '体重',
              suffixText: 'kg',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            initialValue: _weight?.toStringAsFixed(1),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '请输入体重';
              }
              final weight = double.tryParse(value);
              if (weight == null || weight < 20 || weight > 300) {
                return '请输入有效体重';
              }
              return null;
            },
            onChanged: (value) {
              _weight = double.tryParse(value);
            },
          ),
          const SizedBox(height: 24),
          Text(
            '活动水平',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          ...ActivityLevel.values.map((level) {
            return RadioListTile<ActivityLevel>(
              title: Text(level.displayName),
              subtitle: Text(level.description),
              value: level,
              groupValue: _selectedActivity,
              onChanged: (value) {
                setState(() {
                  _selectedActivity = value;
                });
              },
            );
          }),
          const SizedBox(height: 24),
          Text(
            '目标',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          ...GoalType.values.map((goal) {
            return RadioListTile<GoalType>(
              title: Text(goal.displayName),
              subtitle: Text(_getGoalSubtitle(goal)),
              value: goal,
              groupValue: _selectedGoal,
              onChanged: (value) {
                setState(() {
                  _selectedGoal = value;
                });
              },
            );
          }),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: () => _saveProfile(context),
              child: const Text(
                '保存设置',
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

  Widget _buildGenderButton(Gender gender) {
    final isSelected = _selectedGender == gender;
    final colorScheme = Theme.of(context).colorScheme;

    return OutlinedButton(
      onPressed: () {
        setState(() {
          _selectedGender = gender;
        });
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: isSelected ? colorScheme.primaryContainer : null,
        side: BorderSide(
          color: isSelected ? colorScheme.primary : Colors.grey,
        ),
      ),
      child: Column(
        children: [
          Icon(
            gender == Gender.male ? Icons.male : Icons.female,
            color: isSelected ? colorScheme.primary : Colors.grey,
          ),
          const SizedBox(height: 4),
          Text(gender.displayName),
        ],
      ),
    );
  }

  String _getGoalSubtitle(GoalType goal) {
    switch (goal) {
      case GoalType.lose:
        return '每日热量缺口约 500 kcal';
      case GoalType.maintain:
        return '保持当前体重';
      case GoalType.gain:
        return '每日热量盈余约 300 kcal';
    }
  }

  void _saveProfile(BuildContext context) async {
    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择性别')),
      );
      return;
    }
    if (_selectedActivity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择活动水平')),
      );
      return;
    }
    if (_selectedGoal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择目标')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final profile = UserProfile(
      gender: _selectedGender!,
      age: _age!,
      heightInCm: _height!,
      weightInKg: _weight!,
      activityLevel: _selectedActivity!,
      goal: _selectedGoal!,
    );

    final provider = Provider.of<AppStateProvider>(context, listen: false);
    await provider.saveUserProfile(profile);

    if (mounted) {
      setState(() {
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('设置已保存')),
      );
    }
  }

  Widget _buildAboutSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '关于',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('轻食'),
            subtitle: const Text('版本 1.0.0'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: const Text('计算公式'),
            subtitle: const Text('使用 Mifflin-St Jeor 公式计算 BMR'),
          ),
        ),
      ],
    );
  }
}
