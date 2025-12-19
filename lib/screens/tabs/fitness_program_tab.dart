import 'package:flutter/material.dart';
import '../../models/program_model.dart';
import '../../models/exercise_model.dart';
import '../../services/program_service.dart';
import '../../features/auth/services/auth_service.dart';
import '../../widgets/home_widgets.dart';
import 'my_program_tab.dart';

class FitnessProgramTab extends StatefulWidget {
  const FitnessProgramTab({super.key});

  @override
  State<FitnessProgramTab> createState() => _FitnessProgramTabState();
}

class _FitnessProgramTabState extends State<FitnessProgramTab> {
  final ProgramService _programService = ProgramService();
  final AuthService _authService = AuthService();
  late Future<List<FitnessProgram>> _programsFuture;

  @override
  void initState() {
    super.initState();
    _programsFuture = _programService.getPredefinedPrograms();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Program'),
        elevation: 0,
      ),
      body: FutureBuilder<List<FitnessProgram>>(
        future: _programsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final programs = snapshot.data ?? [];

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: programs.length,
            itemBuilder: (context, index) {
              final program = programs[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ProgramTile(
                  program: program,
                  onTap: () async {
                    // If it's the "Customize" program, navigate to create page
                    if (program.id == 'customize') {
                      final user = await _authService.getCurrentUser();
                      if (user != null && mounted) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => CreateCustomProgramPage(
                              userId: user.id,
                              onProgramCreated: () {
                                // Program created, user can see it in "My Programs" tab
                              },
                            ),
                          ),
                        );
                      } else if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please log in to create custom programs')),
                        );
                      }
                    } else if (program.id == 'ppl') {
                      // Show PPL selection page
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => PPLSelectionPage(),
                        ),
                      );
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ProgramDetailPage(
                            program: program,
                          ),
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ProgramDetailPage extends StatelessWidget {
  final FitnessProgram program;

  const ProgramDetailPage({
    super.key,
    required this.program,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(program.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              program.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Text(
              'Exercises',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: program.exercises.length,
              itemBuilder: (context, index) {
                final exercise = program.exercises[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ExerciseCard(
                    exercise: exercise,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => ExerciseDetailDialog(
                          exercise: exercise,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ExerciseDetailDialog extends StatelessWidget {
  final Exercise exercise;

  const ExerciseDetailDialog({
    super.key,
    required this.exercise,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(exercise.name),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Text(exercise.description),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    label: 'Sets',
                    value: exercise.sets.toString(),
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    label: 'Reps',
                    value: exercise.reps.toString(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _InfoItem(
              label: 'Rest Time',
              value: '${exercise.restSeconds} seconds',
            ),
            if (exercise.muscleGroup != null) ...[
              const SizedBox(height: 12),
              _InfoItem(
                label: 'Muscle Group',
                value: exercise.muscleGroup!,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _InfoItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class PPLSelectionPage extends StatelessWidget {
  const PPLSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PPL Program'),
        elevation: 0,
      ),
      body: FutureBuilder<List<FitnessProgram>>(
        future: ProgramService().getPPLPrograms(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final pplPrograms = snapshot.data ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose Your Training Day',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'PPL (Push/Pull/Legs) is a 6-day training split. Select which day you want to train:',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                ...pplPrograms.map((program) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _PPLDayCard(
                        program: program,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => ProgramDetailPage(
                                program: program,
                              ),
                            ),
                          );
                        },
                      ),
                    )),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PPLDayCard extends StatelessWidget {
  final FitnessProgram program;
  final VoidCallback onTap;

  const _PPLDayCard({
    required this.program,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    String dayType = '';
    IconData icon = Icons.fitness_center;
    Color color = const Color(0xFF6C63FF);

    if (program.id.contains('push')) {
      dayType = 'Push';
      icon = Icons.trending_up;
      color = Colors.blue;
    } else if (program.id.contains('pull')) {
      dayType = 'Pull';
      icon = Icons.trending_down;
      color = Colors.green;
    } else if (program.id.contains('legs')) {
      dayType = 'Legs';
      icon = Icons.directions_walk;
      color = Colors.orange;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(16),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    program.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.fitness_center,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${program.exercises.length} exercises',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
