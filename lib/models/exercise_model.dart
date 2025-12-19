class Exercise {
  final String id;
  final String name;
  final String description;
  final int sets;
  final int reps;
  final int restSeconds;
  final String? muscleGroup;

  Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.muscleGroup,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'sets': sets,
      'reps': reps,
      'restSeconds': restSeconds,
      'muscleGroup': muscleGroup,
    };
  }

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      sets: map['sets'] ?? 0,
      reps: map['reps'] ?? 0,
      restSeconds: map['restSeconds'] ?? 0,
      muscleGroup: map['muscleGroup'],
    );
  }

  Exercise copyWith({
    String? id,
    String? name,
    String? description,
    int? sets,
    int? reps,
    int? restSeconds,
    String? muscleGroup,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
      muscleGroup: muscleGroup ?? this.muscleGroup,
    );
  }
}

