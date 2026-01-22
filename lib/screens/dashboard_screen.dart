import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../models/workout.dart';
import '../models/water.dart';
import '../models/step.dart';
import '../widgets/progress_card.dart';
import 'workout_screen.dart';
import 'todo_screen.dart';
import 'mood_screen.dart';
import 'water_screen.dart';
import 'step_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late AuthService _authService;
  late StorageService _storageService;
  DateTime _selectedDate = DateTime.now();
  List<Workout> _workouts = [];
  WaterIntake? _waterIntake;
  StepData? _stepData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initServices();
  }

  Future<void> _initServices() async {
    _authService = AuthService();
    _storageService = StorageService();
    await _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final workouts = await _storageService.getWorkouts(_selectedDate);
      final water = await _storageService.getWaterIntake(_selectedDate);
      final steps = await _storageService.getStepData(_selectedDate);
      setState(() {
        _workouts = workouts;
        _waterIntake = water;
        _stepData = steps;
      });
    } catch (e) {
      print('Error loading dashboard data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _changeDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });
    _loadData();
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _navigateToScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    // Reload data when returning from any screen
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Date selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_left),
                        onPressed: () => _changeDate(-1),
                      ),
                      Text(
                        '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_right),
                        onPressed: () => _changeDate(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Progress cards
                  Expanded(
                    child: ListView(
                      children: [
                        ProgressCard(
                          title: 'Steps',
                          current: _stepData?.steps ?? 0,
                          goal: _stepData?.goal ?? 10000,
                          unit: 'steps',
                          onTap: () => _navigateToScreen(
                            StepScreen(date: _selectedDate),
                          ),
                        ),
                        ProgressCard(
                          title: 'Water Intake',
                          current: _waterIntake?.glasses ?? 0,
                          goal: _waterIntake?.goal ?? 8,
                          unit: 'glasses',
                          onTap: () => _navigateToScreen(
                            WaterScreen(date: _selectedDate),
                          ),
                        ),
                        ProgressCard(
                          title: 'Workouts',
                          current: _workouts.length,
                          goal: 1, // Completed workouts count
                          unit: 'completed',
                          onTap: () => _navigateToScreen(
                            WorkoutScreen(date: _selectedDate),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'To-Do'),
          BottomNavigationBarItem(icon: Icon(Icons.mood), label: 'Mood'),
        ],
        onTap: (index) {
          switch (index) {
            case 1:
              _navigateToScreen(TodoScreen(date: _selectedDate));
              break;
            case 2:
              _navigateToScreen(MoodScreen(date: _selectedDate));
              break;
          }
        },
      ),
    );
  }
}
