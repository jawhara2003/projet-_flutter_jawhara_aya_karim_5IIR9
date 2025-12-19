class UserGoal {
  final String id;
  final String userId;
  final String goalType; // 'lose-weight', 'maintain-weight', 'gain-muscle'
  final double weight;
  final double height;
  final int age;
  final String gender;
  final String activityLevel;
  final double bmr;
  final double dailyCalories;
  final double dailyProtein; // in grams
  final double dailyCarbs; // in grams
  final double dailyFat; // in grams
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserGoal({
    required this.id,
    required this.userId,
    required this.goalType,
    required this.weight,
    required this.height,
    required this.age,
    required this.gender,
    required this.activityLevel,
    required this.bmr,
    required this.dailyCalories,
    required this.dailyProtein,
    required this.dailyCarbs,
    required this.dailyFat,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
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
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory UserGoal.fromMap(Map<String, dynamic> map) {
    return UserGoal(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      goalType: map['goalType'] ?? '',
      weight: (map['weight'] ?? 0).toDouble(),
      height: (map['height'] ?? 0).toDouble(),
      age: map['age'] ?? 0,
      gender: map['gender'] ?? '',
      activityLevel: map['activityLevel'] ?? '',
      bmr: (map['bmr'] ?? 0).toDouble(),
      dailyCalories: (map['dailyCalories'] ?? 0).toDouble(),
      dailyProtein: (map['dailyProtein'] ?? 0).toDouble(),
      dailyCarbs: (map['dailyCarbs'] ?? 0).toDouble(),
      dailyFat: (map['dailyFat'] ?? 0).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  UserGoal copyWith({
    String? id,
    String? userId,
    String? goalType,
    double? weight,
    double? height,
    int? age,
    String? gender,
    String? activityLevel,
    double? bmr,
    double? dailyCalories,
    double? dailyProtein,
    double? dailyCarbs,
    double? dailyFat,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserGoal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      goalType: goalType ?? this.goalType,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      activityLevel: activityLevel ?? this.activityLevel,
      bmr: bmr ?? this.bmr,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      dailyProtein: dailyProtein ?? this.dailyProtein,
      dailyCarbs: dailyCarbs ?? this.dailyCarbs,
      dailyFat: dailyFat ?? this.dailyFat,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

