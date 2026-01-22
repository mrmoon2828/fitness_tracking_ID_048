import 'package:flutter/material.dart';
 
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
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    _storageService = StorageService();
    await _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    setState(() => _isLoading = true);
    try {
      final workouts = await _storageService.getWorkouts(widget.date);
      setState(() {
        _workouts = workouts;
      });
    } catch (e) {
      print('Error loading workouts: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading workouts: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addWorkout() async {
    final name = _nameController.text.trim();
    final duration = _durationController.text.trim();
    if (name.isEmpty || duration.isEmpty) return;

    final parsedDuration = int.tryParse(duration);
    if (parsedDuration == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid number for duration (minutes).')),
        );
      }
      return;
    }

    final workout = Workout(
      id: const Uuid().v4(),
      name: name,
      duration: parsedDuration,
      notes: _notesController.text.trim(),
      date: widget.date,
    );
    
    // Add to local list immediately
    setState(() {
      _workouts.add(workout);
    });
    _clearControllers();

    // Save individual workout to Supabase
    try {
      await _storageService.saveWorkout(workout);
      // Reload to confirm save
      await _loadWorkouts();
    } catch (e) {
      print('Error adding workout: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding workout: $e')),
        );
      }
    }
  }

  void _clearControllers() {
    _nameController.clear();
    _durationController.clear();
    _notesController.clear();
  }

  Future<void> _editWorkout(Workout workout) async {
    _nameController.text = workout.name;
    _durationController.text = workout.duration.toString();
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
              final newName = _nameController.text.trim();
              final newDurationStr = _durationController.text.trim();
              final newNotes = _notesController.text.trim();

              final newDuration = int.tryParse(newDurationStr);
              if (newDuration == null) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid number for duration (minutes).')),
                  );
                }
                return;
              }

              workout.name = newName;
              workout.duration = newDuration;
              workout.notes = newNotes;

              // Save individual workout to Supabase
              try {
                await _storageService.saveWorkout(workout);
                // Reload to confirm save
                await _loadWorkouts();
              } catch (e) {
                print('Error updating workout: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating workout: $e')),
                  );
                }
              }

              _clearControllers();
              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteWorkout(Workout workout) async {
    // Remove from local list immediately
    _workouts.remove(workout);
    setState(() {});

    // Delete from Supabase
    try {
      await _storageService.deleteWorkout(workout.id);
      // Reload to confirm deletion
      await _loadWorkouts();
    } catch (e) {
      print('Error deleting workout: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting workout: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workouts')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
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
                    child: _workouts.isEmpty
                        ? const Center(
                            child: Text('No workouts yet. Add one to get started!'),
                          )
                        : ListView.builder(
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
