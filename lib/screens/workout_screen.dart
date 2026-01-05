import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../services/storage_service.dart';
import '../models/workout.dart';

class WorkoutScreen extends StatefulWidget {
  final DateTime date;

  const WorkoutScreen({super.key, required this.date});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late StorageService _storageService;
  List<Workout> _workouts = [];
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    final prefs = await SharedPreferences.getInstance();
    _storageService = StorageService(prefs);
    await _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    final workouts = await _storageService.getWorkouts(widget.date);
    setState(() {
      _workouts = workouts;
    });
  }

  Future<void> _addWorkout() async {
    final name = _nameController.text.trim();
    final duration = _durationController.text.trim();
    if (name.isEmpty || duration.isEmpty) return;

    final workout = Workout(
      id: const Uuid().v4(),
      name: name,
      duration: duration,
      notes: _notesController.text.trim(),
      date: widget.date,
    );
    _workouts.add(workout);
    await _storageService.saveWorkouts(widget.date, _workouts);
    _clearControllers();
    setState(() {});
  }

  void _clearControllers() {
    _nameController.clear();
    _durationController.clear();
    _notesController.clear();
  }

  Future<void> _editWorkout(Workout workout) async {
    _nameController.text = workout.name;
    _durationController.text = workout.duration;
    _notesController.text = workout.notes;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Workout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _durationController,
              decoration: const InputDecoration(labelText: 'Duration'),
            ),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              workout.name = _nameController.text.trim();
              workout.duration = _durationController.text.trim();
              workout.notes = _notesController.text.trim();
              await _storageService.saveWorkouts(widget.date, _workouts);
              _clearControllers();
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteWorkout(Workout workout) async {
    _workouts.remove(workout);
    await _storageService.saveWorkouts(widget.date, _workouts);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workouts')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Add workout form
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Workout Name'),
            ),
            TextField(
              controller: _durationController,
              decoration: const InputDecoration(labelText: 'Duration'),
            ),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            ElevatedButton(
              onPressed: _addWorkout,
              child: const Text('Add Workout'),
            ),
            const SizedBox(height: 20),
            // List of workouts
            Expanded(
              child: ListView.builder(
                itemCount: _workouts.length,
                itemBuilder: (context, index) {
                  final workout = _workouts[index];
                  return Card(
                    child: ListTile(
                      title: Text(workout.name),
                      subtitle: Text('${workout.duration} - ${workout.notes}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _editWorkout(workout),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _deleteWorkout(workout),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
