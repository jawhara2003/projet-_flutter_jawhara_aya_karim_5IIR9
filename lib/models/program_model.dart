import 'exercise_model.dart';

class FitnessProgram {
  final String id;
  final String name;
  final String description;
  final List<Exercise> exercises;
  final bool isCustom;
  final String? userId;

  FitnessProgram({
    required this.id,
    required this.name,
    required this.description,
    required this.exercises,
    this.isCustom = false,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'isCustom': isCustom,
      'userId': userId,
    };
  }

  factory FitnessProgram.fromMap(Map<String, dynamic> map) {
    return FitnessProgram(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      exercises: (map['exercises'] as List<dynamic>?)
              ?.map((e) => Exercise.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      isCustom: map['isCustom'] ?? false,
      userId: map['userId'],
    );
  }

  FitnessProgram copyWith({
    String? id,
    String? name,
    String? description,
    List<Exercise>? exercises,
    bool? isCustom,
    String? userId,
  }) {
    return FitnessProgram(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      exercises: exercises ?? this.exercises,
      isCustom: isCustom ?? this.isCustom,
      userId: userId ?? this.userId,
    );
  }
}

