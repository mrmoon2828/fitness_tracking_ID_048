import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/storage_service.dart';
import '../models/water.dart';

class WaterScreen extends StatefulWidget {
  final DateTime date;

  const WaterScreen({super.key, required this.date});

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  late StorageService _storageService;
  WaterIntake? _waterIntake;
  int _goal = 8;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    final prefs = await SharedPreferences.getInstance();
    _storageService = StorageService(prefs);
    await _loadWaterIntake();
  }

  Future<void> _loadWaterIntake() async {
    final water = await _storageService.getWaterIntake(widget.date);
    setState(() {
      _waterIntake =
          water ?? WaterIntake(glasses: 0, goal: _goal, date: widget.date);
    });
  }

  Future<void> _setGoal(int goal) async {
    _goal = goal;
    if (_waterIntake != null) {
      _waterIntake = WaterIntake(
        glasses: _waterIntake!.glasses,
        goal: goal,
        date: widget.date,
      );
      await _storageService.saveWaterIntake(_waterIntake!);
      setState(() {});
    }
  }

  Future<void> _addGlass() async {
    if (_waterIntake != null) {
      final newGlasses = _waterIntake!.glasses + 1;
      _waterIntake = WaterIntake(
        glasses: newGlasses,
        goal: _waterIntake!.goal,
        date: widget.date,
      );
      await _storageService.saveWaterIntake(_waterIntake!);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _waterIntake != null
        ? (_waterIntake!.glasses / _waterIntake!.goal).clamp(0.0, 1.0)
        : 0.0;
    return Scaffold(
      appBar: AppBar(title: const Text('Water Intake')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Daily Goal: $_goal glasses'),
            Slider(
              value: _goal.toDouble(),
              min: 1,
              max: 20,
              divisions: 19,
              label: _goal.toString(),
              onChanged: (value) => _setGoal(value.toInt()),
            ),
            const SizedBox(height: 20),
            Text('${_waterIntake?.glasses ?? 0} / $_goal glasses'),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _addGlass,
              icon: const Icon(Icons.local_drink),
              label: const Text('Add a Glass'),
            ),
          ],
        ),
      ),
    );
  }
}
