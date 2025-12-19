import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/goal_model.dart';

class GoalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Calculate BMR using Mifflin-St Jeor Equation
  double calculateBMR({
    required double weight,
    required double height,
    required int age,
    required String gender,
  }) {
    // Weight in kg, height in cm
    double bmr;
    if (gender.toLowerCase() == 'male') {
      bmr = 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      bmr = 10 * weight + 6.25 * height - 5 * age - 161;
    }
    return bmr;
  }

  // Activity multipliers
  double getActivityMultiplier(String activityLevel) {
    switch (activityLevel.toLowerCase()) {
      case 'sedentary':
        return 1.2; // Little or no exercise
      case 'light':
        return 1.375; // Exercise 1-3 times/week
      case 'moderate':
        return 1.55; // Exercise 4-5 times/week
      case 'active':
        return 1.725; // Daily exercise or intense exercise 3-4 times/week
      case 'very_active':
        return 1.9; // Intense exercise 6-7 times/week
      case 'extra_active':
        return 2.0; // Very intense exercise daily or physical job
      default:
        return 1.2;
    }
  }

  // Calculate daily calories based on goal
  double calculateDailyCalories({
    required double bmr,
    required String activityLevel,
    required String goalType,
  }) {
    final tdee = bmr * getActivityMultiplier(activityLevel);

    switch (goalType.toLowerCase()) {
      case 'lose-weight':
        return tdee - 500; // 500 calorie deficit
      case 'maintain-weight':
        return tdee;
      case 'gain-muscle':
        return tdee + 500; // 500 calorie surplus
      default:
        return tdee;
    }
  }

  // Calculate daily protein requirement (in grams)
  double calculateDailyProtein({
    required double weight,
    required String goalType,
  }) {
    // Protein per kg body weight based on goal
    double proteinPerKg;
    switch (goalType.toLowerCase()) {
      case 'lose-weight':
        proteinPerKg = 1.8; // Higher protein helps preserve muscle during weight loss
        break;
      case 'maintain-weight':
        proteinPerKg = 1.6; // Standard maintenance
        break;
      case 'gain-muscle':
        proteinPerKg = 2.2; // Higher protein for muscle building
        break;
      default:
        proteinPerKg = 1.6;
    }
    return weight * proteinPerKg;
  }

  // Calculate daily carbs requirement (in grams)
  double calculateDailyCarbs({
    required double dailyCalories,
    required double dailyProtein,
    required String goalType,
  }) {
    // Protein calories (4 calories per gram)
    final proteinCalories = dailyProtein * 4;
    
    // Remaining calories for carbs and fat
    final remainingCalories = dailyCalories - proteinCalories;
    
    // Carbs percentage based on goal
    double carbsPercentage;
    switch (goalType.toLowerCase()) {
      case 'lose-weight':
        carbsPercentage = 0.35; // Lower carbs for weight loss
        break;
      case 'maintain-weight':
        carbsPercentage = 0.45; // Balanced
        break;
      case 'gain-muscle':
        carbsPercentage = 0.50; // Higher carbs for energy and muscle building
        break;
      default:
        carbsPercentage = 0.45;
    }
    
    // Carbs calories (4 calories per gram)
    final carbsCalories = remainingCalories * carbsPercentage;
    return carbsCalories / 4;
  }

  // Calculate daily fat requirement (in grams)
  double calculateDailyFat({
    required double dailyCalories,
    required double dailyProtein,
    required double dailyCarbs,
  }) {
    // Protein calories (4 calories per gram)
    final proteinCalories = dailyProtein * 4;
    // Carbs calories (4 calories per gram)
    final carbsCalories = dailyCarbs * 4;
    // Remaining calories for fat
    final fatCalories = dailyCalories - proteinCalories - carbsCalories;
    // Fat (9 calories per gram)
    return fatCalories / 9;
  }

  // Save user goal
  Future<void> saveUserGoal({
    required String userId,
    required String goalType,
    required double weight,
    required double height,
    required int age,
    required String gender,
    required String activityLevel,
  }) async {
    final bmr = calculateBMR(
      weight: weight,
      height: height,
      age: age,
      gender: gender,
    );

    final dailyCalories = calculateDailyCalories(
      bmr: bmr,
      activityLevel: activityLevel,
      goalType: goalType,
    );

    final dailyProtein = calculateDailyProtein(
      weight: weight,
      goalType: goalType,
    );

    final dailyCarbs = calculateDailyCarbs(
      dailyCalories: dailyCalories,
      dailyProtein: dailyProtein,
      goalType: goalType,
    );

    final dailyFat = calculateDailyFat(
      dailyCalories: dailyCalories,
      dailyProtein: dailyProtein,
      dailyCarbs: dailyCarbs,
    );

    final goalId = _firestore.collection('user_goals').doc().id;
    final goal = UserGoal(
      id: goalId,
      userId: userId,
      goalType: goalType,
      weight: weight,
      height: height,
      age: age,
      gender: gender,
      activityLevel: activityLevel,
      bmr: bmr,
      dailyCalories: dailyCalories,
      dailyProtein: dailyProtein,
      dailyCarbs: dailyCarbs,
      dailyFat: dailyFat,
      createdAt: DateTime.now(),
    );

    await _firestore.collection('user_goals').doc(goalId).set(goal.toMap());
  }

  // Get user goal
  Future<UserGoal?> getUserGoal(String userId) async {
    final snapshot = await _firestore
        .collection('user_goals')
        .where('userId', isEqualTo: userId)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    // Sort by createdAt in memory to avoid needing a composite index
    final goals = snapshot.docs
        .map((doc) => UserGoal.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
    
    goals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return goals.first;
  }

  // Update user goal
  Future<void> updateUserGoal({
    required String userId,
    required String goalId,
    required String goalType,
    required double weight,
    required double height,
    required int age,
    required String gender,
    required String activityLevel,
  }) async {
    final bmr = calculateBMR(
      weight: weight,
      height: height,
      age: age,
      gender: gender,
    );

    final dailyCalories = calculateDailyCalories(
      bmr: bmr,
      activityLevel: activityLevel,
      goalType: goalType,
    );

    final dailyProtein = calculateDailyProtein(
      weight: weight,
      goalType: goalType,
    );

    final dailyCarbs = calculateDailyCarbs(
      dailyCalories: dailyCalories,
      dailyProtein: dailyProtein,
      goalType: goalType,
    );

    final dailyFat = calculateDailyFat(
      dailyCalories: dailyCalories,
      dailyProtein: dailyProtein,
      dailyCarbs: dailyCarbs,
    );

    await _firestore.collection('user_goals').doc(goalId).update({
      'goalType': goalType,
      'weight': weight,
      'height': height,
      'age': age,
      'gender': gender,
      'activityLevel': activityLevel,
      'bmr': bmr,
      'dailyCalories': dailyCalories,
      'dailyProtein': dailyProtein,
      'dailyCarbs': dailyCarbs,
      'dailyFat': dailyFat,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}

