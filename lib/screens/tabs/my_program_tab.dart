import 'package:flutter/material.dart';
import '../../models/program_model.dart';
import '../../models/exercise_model.dart';
import '../../services/program_service.dart';
import '../../widgets/home_widgets.dart';

class MyProgramTab extends StatefulWidget {
  final String userId;

  const MyProgramTab({
    super.key,
    required this.userId,
  });

  @override
  State<MyProgramTab> createState() => _MyProgramTabState();
}

class _MyProgramTabState extends State<MyProgramTab> {
  final ProgramService _programService = ProgramService();
  late Future<List<FitnessProgram>> _customProgramsFuture;

  @override
  void initState() {
    super.initState();
    _loadCustomPrograms();
  }

  void _loadCustomPrograms() {
    _customProgramsFuture = _programService.getUserCustomPrograms(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Program'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => CreateCustomProgramPage(
                userId: widget.userId,
                onProgramCreated: () {
                  setState(() {
                    _loadCustomPrograms();
                  });
                },
              ),
            ),
          );
        },
        tooltip: 'Create New Program',
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<FitnessProgram>>(
        future: _customProgramsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final programs = snapshot.data ?? [];

          if (programs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Custom Programs Yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first custom program',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: programs.length,
            itemBuilder: (context, index) {
              final program = programs[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ProgramTile(
                  program: program,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ProgramDetailPage(
                          program: program,
                          userId: widget.userId,
                          isCustom: true,
                          onProgramUpdated: () {
                            setState(() {
                              _loadCustomPrograms();
                            });
                          },
                        ),
                      ),
                    );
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

class CreateCustomProgramPage extends StatefulWidget {
  final String userId;
  final VoidCallback onProgramCreated;

  const CreateCustomProgramPage({
    super.key,
    required this.userId,
    required this.onProgramCreated,
  });

  @override
  State<CreateCustomProgramPage> createState() => _CreateCustomProgramPageState();
}

class _CreateCustomProgramPageState extends State<CreateCustomProgramPage> {
  final ProgramService _programService = ProgramService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  List<Exercise> _selectedExercises = [];
  bool _isCreating = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createProgram() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter program name')),
      );
      return;
    }

    if (_selectedExercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one exercise')),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      await _programService.saveCustomProgram(
        userId: widget.userId,
        programName: _nameController.text,
        programDescription: _descriptionController.text,
        exercises: _selectedExercises,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Program created successfully')),
        );
        Navigator.of(context).pop();
        widget.onProgramCreated();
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
          _isCreating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Custom Program'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Program Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            Text(
              'Selected Exercises (${_selectedExercises.length})',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.of(context).push<List<Exercise>>(
                  MaterialPageRoute(
                    builder: (context) => ExerciseSelectionPage(
                      selectedExercises: _selectedExercises,
                    ),
                  ),
                );
                if (result != null) {
                  setState(() {
                    _selectedExercises = result;
                  });
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Exercises'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _selectedExercises.length,
              itemBuilder: (context, index) {
                final exercise = _selectedExercises[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(exercise.name),
                    subtitle: Text('${exercise.sets}x${exercise.reps}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          _selectedExercises.removeAt(index);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isCreating ? null : _createProgram,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Create Program',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExerciseSelectionPage extends StatefulWidget {
  final List<Exercise> selectedExercises;

  const ExerciseSelectionPage({
    super.key,
    required this.selectedExercises,
  });

  @override
  State<ExerciseSelectionPage> createState() => _ExerciseSelectionPageState();
}

class _ExerciseSelectionPageState extends State<ExerciseSelectionPage> {
  final ProgramService _programService = ProgramService();
  late List<Exercise> _selected;
  late Future<List<Exercise>> _allExercisesFuture;

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.selectedExercises);
    _allExercisesFuture = _programService.getAllExercises();
  }

  void _toggleExercise(Exercise exercise) {
    setState(() {
      final index = _selected.indexWhere((e) => e.id == exercise.id);
      if (index >= 0) {
        _selected.removeAt(index);
      } else {
        _selected.add(exercise);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Exercises'),
      ),
      body: FutureBuilder<List<Exercise>>(
        future: _allExercisesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final allExercises = snapshot.data ?? [];

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: allExercises.length,
            itemBuilder: (context, index) {
              final exercise = allExercises[index];
              final isSelected = _selected.any((e) => e.id == exercise.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  title: Text(exercise.name),
                  subtitle: Text('${exercise.sets}x${exercise.reps} - Rest: ${exercise.restSeconds}s'),
                  value: isSelected,
                  onChanged: (_) => _toggleExercise(exercise),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pop(_selected);
        },
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.done),
      ),
    );
  }
}

class ProgramDetailPage extends StatelessWidget {
  final FitnessProgram program;
  final String userId;
  final bool isCustom;
  final VoidCallback onProgramUpdated;

  const ProgramDetailPage({
    super.key,
    required this.program,
    required this.userId,
    this.isCustom = false,
    required this.onProgramUpdated,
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
                    onTap: () {},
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
