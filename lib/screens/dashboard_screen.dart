import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  @override
  void initState() {
    super.initState();
    _initServices();
    _loadData();
  }

  Future<void> _initServices() async {
    final prefs = await SharedPreferences.getInstance();
    _authService = AuthService(prefs);
    _storageService = StorageService(prefs);
  }

  Future<void> _loadData() async {
    final workouts = await _storageService.getWorkouts(_selectedDate);
    final water = await _storageService.getWaterIntake(_selectedDate);
    final steps = await _storageService.getStepData(_selectedDate);
    setState(() {
      _workouts = workouts;
      _waterIntake = water;
      _stepData = steps;
    });
  }

  void _changeDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });
    _loadData();
  }

  Future<void> _logout() async {
    await _authService.logout();
    Navigator.pushReplacementNamed(context, '/login');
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
      body: Padding(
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
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StepScreen(date: _selectedDate),
                      ),
                    ).then((_) => _loadData()),
                  ),
                  ProgressCard(
                    title: 'Water Intake',
                    current: _waterIntake?.glasses ?? 0,
                    goal: _waterIntake?.goal ?? 8,
                    unit: 'glasses',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WaterScreen(date: _selectedDate),
                      ),
                    ).then((_) => _loadData()),
                  ),
                  ProgressCard(
                    title: 'Workouts',
                    current: _workouts.length,
                    goal: 1, // Completed workouts count
                    unit: 'completed',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            WorkoutScreen(date: _selectedDate),
                      ),
                    ).then((_) => _loadData()),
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TodoScreen(date: _selectedDate),
                ),
              );
              break;
            case 2:
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MoodScreen(date: _selectedDate),
                ),
              );
              break;
          }
        },
      ),
    );
  }
}
