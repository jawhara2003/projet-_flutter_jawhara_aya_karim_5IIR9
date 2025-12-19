import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/program_model.dart';
import '../models/exercise_model.dart';

class ProgramService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get PPL sub-programs (Push, Pull, Legs)
  Future<List<FitnessProgram>> getPPLPrograms() async {
    return [
      FitnessProgram(
        id: 'ppl-push',
        name: 'PPL - Push Day',
        description: 'Push day focuses on chest, shoulders, and triceps. Perfect for building upper body pushing strength.',
        exercises: [
          Exercise(
            id: 'ppl-push-1',
            name: 'Bench Press',
            description: 'Primary chest exercise targeting pectorals, anterior deltoids, and triceps',
            sets: 4,
            reps: 8,
            restSeconds: 120,
            muscleGroup: 'Chest',
          ),
          Exercise(
            id: 'ppl-push-2',
            name: 'Overhead Press',
            description: 'Shoulder development targeting anterior and medial deltoids, triceps',
            sets: 3,
            reps: 8,
            restSeconds: 90,
            muscleGroup: 'Shoulders',
          ),
          Exercise(
            id: 'ppl-push-3',
            name: 'Incline Dumbbell Press',
            description: 'Upper chest development',
            sets: 3,
            reps: 10,
            restSeconds: 90,
            muscleGroup: 'Chest',
          ),
          Exercise(
            id: 'ppl-push-4',
            name: 'Lateral Raises',
            description: 'Isolated shoulder width development',
            sets: 3,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Shoulders',
          ),
          Exercise(
            id: 'ppl-push-5',
            name: 'Tricep Dips',
            description: 'Tricep isolation exercise',
            sets: 3,
            reps: 10,
            restSeconds: 60,
            muscleGroup: 'Triceps',
          ),
          Exercise(
            id: 'ppl-push-6',
            name: 'Tricep Pushdowns',
            description: 'Cable tricep isolation',
            sets: 3,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Triceps',
          ),
        ],
      ),
      FitnessProgram(
        id: 'ppl-pull',
        name: 'PPL - Pull Day',
        description: 'Pull day focuses on back and biceps. Builds a strong, wide back and powerful biceps.',
        exercises: [
          Exercise(
            id: 'ppl-pull-1',
            name: 'Barbell Rows',
            description: 'Primary back exercise targeting lats, rhomboids, and rear delts',
            sets: 4,
            reps: 8,
            restSeconds: 120,
            muscleGroup: 'Back',
          ),
          Exercise(
            id: 'ppl-pull-2',
            name: 'Pull-ups',
            description: 'Upper body pulling strength, targeting lats and biceps',
            sets: 3,
            reps: 10,
            restSeconds: 90,
            muscleGroup: 'Back',
          ),
          Exercise(
            id: 'ppl-pull-3',
            name: 'Lat Pulldowns',
            description: 'Lat width development',
            sets: 3,
            reps: 10,
            restSeconds: 90,
            muscleGroup: 'Back',
          ),
          Exercise(
            id: 'ppl-pull-4',
            name: 'Seated Cable Rows',
            description: 'Back thickness and mid-traps',
            sets: 3,
            reps: 10,
            restSeconds: 90,
            muscleGroup: 'Back',
          ),
          Exercise(
            id: 'ppl-pull-5',
            name: 'Barbell Curls',
            description: 'Bicep mass builder',
            sets: 3,
            reps: 10,
            restSeconds: 60,
            muscleGroup: 'Biceps',
          ),
          Exercise(
            id: 'ppl-pull-6',
            name: 'Hammer Curls',
            description: 'Brachialis and bicep development',
            sets: 3,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Biceps',
          ),
        ],
      ),
      FitnessProgram(
        id: 'ppl-legs',
        name: 'PPL - Legs Day',
        description: 'Leg day focuses on quadriceps, hamstrings, glutes, and calves. Builds powerful lower body strength.',
        exercises: [
          Exercise(
            id: 'ppl-legs-1',
            name: 'Barbell Squats',
            description: 'King of leg exercises targeting quadriceps, glutes, and core',
            sets: 4,
            reps: 8,
            restSeconds: 120,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: 'ppl-legs-2',
            name: 'Romanian Deadlifts',
            description: 'Hamstring and glute development',
            sets: 3,
            reps: 8,
            restSeconds: 90,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: 'ppl-legs-3',
            name: 'Leg Press',
            description: 'Quadriceps and glute mass builder',
            sets: 3,
            reps: 12,
            restSeconds: 90,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: 'ppl-legs-4',
            name: 'Walking Lunges',
            description: 'Unilateral leg strength and stability',
            sets: 3,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: 'ppl-legs-5',
            name: 'Leg Curls',
            description: 'Hamstring isolation',
            sets: 3,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: 'ppl-legs-6',
            name: 'Calf Raises',
            description: 'Calf development',
            sets: 4,
            reps: 15,
            restSeconds: 45,
            muscleGroup: 'Legs',
          ),
        ],
      ),
    ];
  }

  // Predefined programs with exercises
  Future<List<FitnessProgram>> getPredefinedPrograms() async {
    return [
      FitnessProgram(
        id: 'ppl',
        name: 'PPL (Push/Pull/Legs)',
        description: 'A 6-day split focusing on push, pull, and leg movements. Perfect for intermediate to advanced lifters. Click to choose Push, Pull, or Legs day.',
        exercises: [], // Empty - will show selection page
      ),
      FitnessProgram(
        id: 'arnold-split',
        name: 'Arnold Split',
        description: 'A 6-day training split popularized by Arnold Schwarzenegger. Focuses on chest/back, shoulders/arms, and legs.',
        exercises: [
          Exercise(
            id: '10',
            name: 'Incline Bench Press',
            description: 'Upper chest, shoulders',
            sets: 4,
            reps: 8,
            restSeconds: 120,
            muscleGroup: 'Chest',
          ),
          Exercise(
            id: '11',
            name: 'Wide Grip Pull-ups',
            description: 'Back width',
            sets: 4,
            reps: 10,
            restSeconds: 90,
            muscleGroup: 'Back',
          ),
          Exercise(
            id: '12',
            name: 'Dumbbell Flyes',
            description: 'Chest isolation',
            sets: 3,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Chest',
          ),
          Exercise(
            id: '13',
            name: 'Seated Rows',
            description: 'Back thickness',
            sets: 3,
            reps: 10,
            restSeconds: 90,
            muscleGroup: 'Back',
          ),
          Exercise(
            id: '14',
            name: 'Lateral Raises',
            description: 'Shoulder width',
            sets: 4,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Shoulders',
          ),
          Exercise(
            id: '15',
            name: 'Barbell Curls',
            description: 'Bicep mass',
            sets: 4,
            reps: 10,
            restSeconds: 60,
            muscleGroup: 'Biceps',
          ),
          Exercise(
            id: '16',
            name: 'Tricep Extensions',
            description: 'Tricep mass',
            sets: 4,
            reps: 10,
            restSeconds: 60,
            muscleGroup: 'Triceps',
          ),
          Exercise(
            id: '17',
            name: 'Front Squats',
            description: 'Quadriceps focus',
            sets: 4,
            reps: 8,
            restSeconds: 120,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: '18',
            name: 'Leg Curls',
            description: 'Hamstrings',
            sets: 3,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Legs',
          ),
        ],
      ),
      FitnessProgram(
        id: 'upper-body',
        name: 'Upper Body',
        description: 'A comprehensive upper body workout targeting chest, back, shoulders, and arms.',
        exercises: [
          Exercise(
            id: '19',
            name: 'Bench Press',
            description: 'Chest, shoulders, triceps',
            sets: 4,
            reps: 8,
            restSeconds: 120,
            muscleGroup: 'Chest',
          ),
          Exercise(
            id: '20',
            name: 'Bent Over Rows',
            description: 'Back, biceps',
            sets: 4,
            reps: 8,
            restSeconds: 120,
            muscleGroup: 'Back',
          ),
          Exercise(
            id: '21',
            name: 'Overhead Press',
            description: 'Shoulders, triceps',
            sets: 3,
            reps: 8,
            restSeconds: 90,
            muscleGroup: 'Shoulders',
          ),
          Exercise(
            id: '22',
            name: 'Lat Pulldowns',
            description: 'Back width',
            sets: 3,
            reps: 10,
            restSeconds: 90,
            muscleGroup: 'Back',
          ),
          Exercise(
            id: '23',
            name: 'Dumbbell Curls',
            description: 'Biceps',
            sets: 3,
            reps: 10,
            restSeconds: 60,
            muscleGroup: 'Biceps',
          ),
          Exercise(
            id: '24',
            name: 'Tricep Pushdowns',
            description: 'Triceps',
            sets: 3,
            reps: 10,
            restSeconds: 60,
            muscleGroup: 'Triceps',
          ),
        ],
      ),
      FitnessProgram(
        id: 'lower-body',
        name: 'Lower Body',
        description: 'A complete lower body workout focusing on legs and glutes.',
        exercises: [
          Exercise(
            id: '25',
            name: 'Barbell Squats',
            description: 'Quadriceps, glutes',
            sets: 4,
            reps: 8,
            restSeconds: 120,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: '26',
            name: 'Romanian Deadlifts',
            description: 'Hamstrings, glutes',
            sets: 4,
            reps: 8,
            restSeconds: 120,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: '27',
            name: 'Leg Press',
            description: 'Quadriceps, glutes',
            sets: 3,
            reps: 12,
            restSeconds: 90,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: '28',
            name: 'Walking Lunges',
            description: 'Quadriceps, glutes',
            sets: 3,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: '29',
            name: 'Leg Curls',
            description: 'Hamstrings',
            sets: 3,
            reps: 12,
            restSeconds: 60,
            muscleGroup: 'Legs',
          ),
          Exercise(
            id: '30',
            name: 'Calf Raises',
            description: 'Calves',
            sets: 4,
            reps: 15,
            restSeconds: 45,
            muscleGroup: 'Legs',
          ),
        ],
      ),
      FitnessProgram(
        id: 'customize',
        name: 'Customize Your Own Program',
        description: 'Create your own personalized workout program by selecting exercises that fit your goals.',
        exercises: [],
      ),
    ];
  }

  // Get all available exercises for custom program creation
  Future<List<Exercise>> getAllExercises() async {
    return [
      Exercise(
        id: 'ex1',
        name: 'Bench Press',
        description: 'Chest, shoulders, triceps',
        sets: 4,
        reps: 8,
        restSeconds: 120,
        muscleGroup: 'Chest',
      ),
      Exercise(
        id: 'ex2',
        name: 'Squats',
        description: 'Quadriceps, glutes',
        sets: 4,
        reps: 8,
        restSeconds: 120,
        muscleGroup: 'Legs',
      ),
      Exercise(
        id: 'ex3',
        name: 'Deadlifts',
        description: 'Back, hamstrings, glutes',
        sets: 4,
        reps: 5,
        restSeconds: 180,
        muscleGroup: 'Back',
      ),
      Exercise(
        id: 'ex4',
        name: 'Overhead Press',
        description: 'Shoulders, triceps',
        sets: 3,
        reps: 8,
        restSeconds: 90,
        muscleGroup: 'Shoulders',
      ),
      Exercise(
        id: 'ex5',
        name: 'Barbell Rows',
        description: 'Back, biceps',
        sets: 4,
        reps: 8,
        restSeconds: 120,
        muscleGroup: 'Back',
      ),
      Exercise(
        id: 'ex6',
        name: 'Pull-ups',
        description: 'Back, biceps',
        sets: 3,
        reps: 10,
        restSeconds: 90,
        muscleGroup: 'Back',
      ),
      Exercise(
        id: 'ex7',
        name: 'Dumbbell Curls',
        description: 'Biceps',
        sets: 3,
        reps: 10,
        restSeconds: 60,
        muscleGroup: 'Biceps',
      ),
      Exercise(
        id: 'ex8',
        name: 'Tricep Dips',
        description: 'Triceps',
        sets: 3,
        reps: 10,
        restSeconds: 60,
        muscleGroup: 'Triceps',
      ),
      Exercise(
        id: 'ex9',
        name: 'Leg Press',
        description: 'Quadriceps, glutes',
        sets: 3,
        reps: 12,
        restSeconds: 90,
        muscleGroup: 'Legs',
      ),
      Exercise(
        id: 'ex10',
        name: 'Lunges',
        description: 'Quadriceps, glutes',
        sets: 3,
        reps: 12,
        restSeconds: 60,
        muscleGroup: 'Legs',
      ),
      Exercise(
        id: 'ex11',
        name: 'Calf Raises',
        description: 'Calves',
        sets: 4,
        reps: 15,
        restSeconds: 45,
        muscleGroup: 'Legs',
      ),
      Exercise(
        id: 'ex12',
        name: 'Lateral Raises',
        description: 'Shoulders',
        sets: 3,
        reps: 12,
        restSeconds: 60,
        muscleGroup: 'Shoulders',
      ),
    ];
  }

  // Save custom program to Firestore
  Future<void> saveCustomProgram({
    required String userId,
    required String programName,
    required String programDescription,
    required List<Exercise> exercises,
  }) async {
    final programId = _firestore.collection('custom_programs').doc().id;
    final program = FitnessProgram(
      id: programId,
      name: programName,
      description: programDescription,
      exercises: exercises,
      isCustom: true,
      userId: userId,
    );

    await _firestore.collection('custom_programs').doc(programId).set(program.toMap());
  }

  // Get user's custom programs
  Future<List<FitnessProgram>> getUserCustomPrograms(String userId) async {
    final snapshot = await _firestore
        .collection('custom_programs')
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs
        .map((doc) => FitnessProgram.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
  }

  // Delete custom program
  Future<void> deleteCustomProgram(String programId) async {
    await _firestore.collection('custom_programs').doc(programId).delete();
  }
}

