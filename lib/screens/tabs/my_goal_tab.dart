import 'package:flutter/material.dart';
import '../../models/goal_model.dart';
import '../../services/goal_service.dart';

class MyGoalTab extends StatefulWidget {
  final String userId;
  final String userGender;

  const MyGoalTab({
    super.key,
    required this.userId,
    required this.userGender,
  });

  @override
  State<MyGoalTab> createState() => _MyGoalTabState();
}

class _MyGoalTabState extends State<MyGoalTab> {
  final GoalService _goalService = GoalService();
  late Future<UserGoal?> _goalFuture;

  @override
  void initState() {
    super.initState();
    _loadGoal();
  }

  void _loadGoal() {
    _goalFuture = _goalService.getUserGoal(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Goal'),
        elevation: 0,
      ),
      body: FutureBuilder<UserGoal?>(
        future: _goalFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final goal = snapshot.data;

          if (goal == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.track_changes,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Goal Set',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your fitness goal',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => CreateGoalPage(
                            userId: widget.userId,
                            userGender: widget.userGender,
                            onGoalCreated: () {
                              setState(() {
                                _loadGoal();
                              });
                            },
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                    ),
                    child: const Text('Create Goal', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _GoalCard(goal: goal),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => EditGoalPage(
                          userId: widget.userId,
                          userGender: widget.userGender,
                          currentGoal: goal,
                          onGoalUpdated: () {
                            setState(() {
                              _loadGoal();
                            });
                          },
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                  ),
                  child: const Text('Update Goal', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final UserGoal goal;

  const _GoalCard({required this.goal});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Goal: ${goal.goalType.replaceAll('-', ' ').toUpperCase()}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF6C63FF),
              ),
            ),
            const SizedBox(height: 16),
            _InfoRow(label: 'Daily Calorie Intake', value: '${goal.dailyCalories.toStringAsFixed(0)} kcal'),
            const SizedBox(height: 12),
            _InfoRow(label: 'BMR', value: '${goal.bmr.toStringAsFixed(0)} kcal'),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Daily Macronutrients',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            _MacroRow(
              label: 'Protein',
              value: '${goal.dailyProtein.toStringAsFixed(1)} g',
              color: Colors.blue,
            ),
            const SizedBox(height: 8),
            _MacroRow(
              label: 'Carbs',
              value: '${goal.dailyCarbs.toStringAsFixed(1)} g',
              color: Colors.orange,
            ),
            const SizedBox(height: 8),
            _MacroRow(
              label: 'Fat',
              value: '${goal.dailyFat.toStringAsFixed(1)} g',
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _InfoRow(label: 'Weight', value: '${goal.weight} kg'),
            const SizedBox(height: 12),
            _InfoRow(label: 'Height', value: '${goal.height} cm'),
            const SizedBox(height: 12),
            _InfoRow(label: 'Age', value: '${goal.age} years'),
            const SizedBox(height: 12),
            _InfoRow(label: 'Activity Level', value: goal.activityLevel),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _MacroRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MacroRow({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class CreateGoalPage extends StatefulWidget {
  final String userId;
  final String userGender;
  final VoidCallback onGoalCreated;

  const CreateGoalPage({
    super.key,
    required this.userId,
    required this.userGender,
    required this.onGoalCreated,
  });

  @override
  State<CreateGoalPage> createState() => _CreateGoalPageState();
}

class _CreateGoalPageState extends State<CreateGoalPage> {
  final GoalService _goalService = GoalService();

  String _selectedGoal = 'lose-weight';
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  String _selectedActivityLevel = 'moderate';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Add listeners to update preview when fields change
    _weightController.addListener(_updatePreview);
    _heightController.addListener(_updatePreview);
    _ageController.addListener(_updatePreview);
  }

  void _updatePreview() {
    setState(() {}); // Trigger rebuild to update preview
  }

  Map<String, double>? _calculateMacros() {
    final weight = double.tryParse(_weightController.text);
    final height = double.tryParse(_heightController.text);
    final age = int.tryParse(_ageController.text);

    if (weight == null || height == null || age == null || weight <= 0 || height <= 0 || age <= 0) {
      return null;
    }

    try {
      final bmr = _goalService.calculateBMR(
        weight: weight,
        height: height,
        age: age,
        gender: widget.userGender,
      );

      final dailyCalories = _goalService.calculateDailyCalories(
        bmr: bmr,
        activityLevel: _selectedActivityLevel,
        goalType: _selectedGoal,
      );

      final dailyProtein = _goalService.calculateDailyProtein(
        weight: weight,
        goalType: _selectedGoal,
      );

      final dailyCarbs = _goalService.calculateDailyCarbs(
        dailyCalories: dailyCalories,
        dailyProtein: dailyProtein,
        goalType: _selectedGoal,
      );

      final dailyFat = _goalService.calculateDailyFat(
        dailyCalories: dailyCalories,
        dailyProtein: dailyProtein,
        dailyCarbs: dailyCarbs,
      );

      return {
        'calories': dailyCalories,
        'protein': dailyProtein,
        'carbs': dailyCarbs,
        'fat': dailyFat,
      };
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _weightController.removeListener(_updatePreview);
    _heightController.removeListener(_updatePreview);
    _ageController.removeListener(_updatePreview);
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _saveGoal() async {
    if (_weightController.text.isEmpty ||
        _heightController.text.isEmpty ||
        _ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final weight = double.tryParse(_weightController.text);
      final height = double.tryParse(_heightController.text);
      final age = int.tryParse(_ageController.text);

      if (weight == null || height == null || age == null) {
        throw Exception('Please enter valid numbers');
      }

      if (weight <= 0 || height <= 0 || age <= 0) {
        throw Exception('Please enter positive values');
      }

      await _goalService.saveUserGoal(
        userId: widget.userId,
        goalType: _selectedGoal,
        weight: weight,
        height: height,
        age: age,
        gender: widget.userGender,
        activityLevel: _selectedActivityLevel,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Goal created successfully')),
        );
        Navigator.of(context).pop();
        widget.onGoalCreated();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Goal'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Your Goal',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            _GoalOptionButton(
              title: 'Lose Weight',
              description: 'Create a calorie deficit',
              isSelected: _selectedGoal == 'lose-weight',
              onTap: () {
                setState(() {
                  _selectedGoal = 'lose-weight';
                });
                _updatePreview();
              },
            ),
            const SizedBox(height: 12),
            _GoalOptionButton(
              title: 'Maintain Weight',
              description: 'Keep your current weight',
              isSelected: _selectedGoal == 'maintain-weight',
              onTap: () {
                setState(() {
                  _selectedGoal = 'maintain-weight';
                });
              },
            ),
            const SizedBox(height: 12),
            _GoalOptionButton(
              title: 'Gain Muscle',
              description: 'Create a calorie surplus',
              isSelected: _selectedGoal == 'gain-muscle',
              onTap: () {
                setState(() {
                  _selectedGoal = 'gain-muscle';
                });
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Body Information',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _heightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Height (cm)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Age (years)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Activity Level',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedActivityLevel,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Activity Level',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _selectedActivityLevel = value!;
                });
                _updatePreview();
              },
              items: [
                DropdownMenuItem(
                  value: 'sedentary',
                  child: const Text('Sedentary: little or no exercise'),
                ),
                DropdownMenuItem(
                  value: 'light',
                  child: const Text('Light: exercise 1-3 times/week'),
                ),
                DropdownMenuItem(
                  value: 'moderate',
                  child: const Text('Moderate: exercise 4-5 times/week'),
                ),
                DropdownMenuItem(
                  value: 'active',
                  child: const Text('Active: daily exercise or intense exercise 3-4 times/week'),
                ),
                DropdownMenuItem(
                  value: 'very_active',
                  child: const Text('Very Active: intense exercise 6-7 times/week'),
                ),
                DropdownMenuItem(
                  value: 'extra_active',
                  child: const Text('Extra Active: very intense exercise daily or physical job'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Macro Preview Card
            Builder(
              builder: (context) {
                final macros = _calculateMacros();
                if (macros == null) {
                  return const SizedBox.shrink();
                }
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: const Color(0xFF6C63FF).withOpacity(0.05),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.restaurant_menu,
                              color: const Color(0xFF6C63FF),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Daily Nutrition Preview',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF6C63FF),
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _MacroRow(
                          label: 'Calories',
                          value: '${macros['calories']!.toStringAsFixed(0)} kcal',
                          color: const Color(0xFF6C63FF),
                        ),
                        const SizedBox(height: 12),
                        _MacroRow(
                          label: 'Protein',
                          value: '${macros['protein']!.toStringAsFixed(1)} g',
                          color: Colors.blue,
                        ),
                        const SizedBox(height: 8),
                        _MacroRow(
                          label: 'Carbs',
                          value: '${macros['carbs']!.toStringAsFixed(1)} g',
                          color: Colors.orange,
                        ),
                        const SizedBox(height: 8),
                        _MacroRow(
                          label: 'Fat',
                          value: '${macros['fat']!.toStringAsFixed(1)} g',
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isSaving ? null : _saveGoal,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Create Goal',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalOptionButton extends StatelessWidget {
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalOptionButton({
    super.key,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF6C63FF) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF6C63FF) : Colors.grey[400]!,
                ),
                color: isSelected ? const Color(0xFF6C63FF) : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EditGoalPage extends StatefulWidget {
  final String userId;
  final String userGender;
  final UserGoal currentGoal;
  final VoidCallback onGoalUpdated;

  const EditGoalPage({
    super.key,
    required this.userId,
    required this.userGender,
    required this.currentGoal,
    required this.onGoalUpdated,
  });

  @override
  State<EditGoalPage> createState() => _EditGoalPageState();
}

class _EditGoalPageState extends State<EditGoalPage> {
  final GoalService _goalService = GoalService();

  late String _selectedGoal;
  late final TextEditingController _weightController;
  late final TextEditingController _heightController;
  late final TextEditingController _ageController;
  late String _selectedActivityLevel;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedGoal = widget.currentGoal.goalType;
    _weightController = TextEditingController(text: widget.currentGoal.weight.toString());
    _heightController = TextEditingController(text: widget.currentGoal.height.toString());
    _ageController = TextEditingController(text: widget.currentGoal.age.toString());
    _selectedActivityLevel = widget.currentGoal.activityLevel;
    // Add listeners to update preview when fields change
    _weightController.addListener(_updatePreview);
    _heightController.addListener(_updatePreview);
    _ageController.addListener(_updatePreview);
  }

  void _updatePreview() {
    setState(() {}); // Trigger rebuild to update preview
  }

  Map<String, double>? _calculateMacros() {
    final weight = double.tryParse(_weightController.text);
    final height = double.tryParse(_heightController.text);
    final age = int.tryParse(_ageController.text);

    if (weight == null || height == null || age == null || weight <= 0 || height <= 0 || age <= 0) {
      return null;
    }

    try {
      final bmr = _goalService.calculateBMR(
        weight: weight,
        height: height,
        age: age,
        gender: widget.userGender,
      );

      final dailyCalories = _goalService.calculateDailyCalories(
        bmr: bmr,
        activityLevel: _selectedActivityLevel,
        goalType: _selectedGoal,
      );

      final dailyProtein = _goalService.calculateDailyProtein(
        weight: weight,
        goalType: _selectedGoal,
      );

      final dailyCarbs = _goalService.calculateDailyCarbs(
        dailyCalories: dailyCalories,
        dailyProtein: dailyProtein,
        goalType: _selectedGoal,
      );

      final dailyFat = _goalService.calculateDailyFat(
        dailyCalories: dailyCalories,
        dailyProtein: dailyProtein,
        dailyCarbs: dailyCarbs,
      );

      return {
        'calories': dailyCalories,
        'protein': dailyProtein,
        'carbs': dailyCarbs,
        'fat': dailyFat,
      };
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _weightController.removeListener(_updatePreview);
    _heightController.removeListener(_updatePreview);
    _ageController.removeListener(_updatePreview);
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _saveGoal() async {
    if (_weightController.text.isEmpty ||
        _heightController.text.isEmpty ||
        _ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final weight = double.tryParse(_weightController.text);
      final height = double.tryParse(_heightController.text);
      final age = int.tryParse(_ageController.text);

      if (weight == null || height == null || age == null) {
        throw Exception('Please enter valid numbers');
      }

      if (weight <= 0 || height <= 0 || age <= 0) {
        throw Exception('Please enter positive values');
      }

      await _goalService.updateUserGoal(
        userId: widget.userId,
        goalId: widget.currentGoal.id,
        goalType: _selectedGoal,
        weight: weight,
        height: height,
        age: age,
        gender: widget.userGender,
        activityLevel: _selectedActivityLevel,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Goal updated successfully')),
        );
        Navigator.of(context).pop();
        widget.onGoalUpdated();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Goal'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Your Goal',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            _GoalOptionButton(
              title: 'Lose Weight',
              description: 'Create a calorie deficit',
              isSelected: _selectedGoal == 'lose-weight',
              onTap: () {
                setState(() {
                  _selectedGoal = 'lose-weight';
                });
                _updatePreview();
              },
            ),
            const SizedBox(height: 12),
            _GoalOptionButton(
              title: 'Maintain Weight',
              description: 'Keep your current weight',
              isSelected: _selectedGoal == 'maintain-weight',
              onTap: () {
                setState(() {
                  _selectedGoal = 'maintain-weight';
                });
              },
            ),
            const SizedBox(height: 12),
            _GoalOptionButton(
              title: 'Gain Muscle',
              description: 'Create a calorie surplus',
              isSelected: _selectedGoal == 'gain-muscle',
              onTap: () {
                setState(() {
                  _selectedGoal = 'gain-muscle';
                });
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Body Information',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _heightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Height (cm)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Age (years)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Activity Level',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedActivityLevel,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Activity Level',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _selectedActivityLevel = value!;
                });
                _updatePreview();
              },
              items: [
                DropdownMenuItem(
                  value: 'sedentary',
                  child: const Text('Sedentary: little or no exercise'),
                ),
                DropdownMenuItem(
                  value: 'light',
                  child: const Text('Light: exercise 1-3 times/week'),
                ),
                DropdownMenuItem(
                  value: 'moderate',
                  child: const Text('Moderate: exercise 4-5 times/week'),
                ),
                DropdownMenuItem(
                  value: 'active',
                  child: const Text('Active: daily exercise or intense exercise 3-4 times/week'),
                ),
                DropdownMenuItem(
                  value: 'very_active',
                  child: const Text('Very Active: intense exercise 6-7 times/week'),
                ),
                DropdownMenuItem(
                  value: 'extra_active',
                  child: const Text('Extra Active: very intense exercise daily or physical job'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Macro Preview Card
            Builder(
              builder: (context) {
                final macros = _calculateMacros();
                if (macros == null) {
                  return const SizedBox.shrink();
                }
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: const Color(0xFF6C63FF).withOpacity(0.05),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.restaurant_menu,
                              color: const Color(0xFF6C63FF),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Daily Nutrition Preview',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF6C63FF),
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _MacroRow(
                          label: 'Calories',
                          value: '${macros['calories']!.toStringAsFixed(0)} kcal',
                          color: const Color(0xFF6C63FF),
                        ),
                        const SizedBox(height: 12),
                        _MacroRow(
                          label: 'Protein',
                          value: '${macros['protein']!.toStringAsFixed(1)} g',
                          color: Colors.blue,
                        ),
                        const SizedBox(height: 8),
                        _MacroRow(
                          label: 'Carbs',
                          value: '${macros['carbs']!.toStringAsFixed(1)} g',
                          color: Colors.orange,
                        ),
                        const SizedBox(height: 8),
                        _MacroRow(
                          label: 'Fat',
                          value: '${macros['fat']!.toStringAsFixed(1)} g',
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isSaving ? null : _saveGoal,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Update Goal',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
