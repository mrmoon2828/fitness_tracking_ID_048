import 'package:flutter/material.dart';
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
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    _storageService = StorageService();
    await _loadWaterIntake();
  }

  Future<void> _loadWaterIntake() async {
    setState(() => _isLoading = true);
    try {
      final water = await _storageService.getWaterIntake(widget.date);
      setState(() {
        if (water != null) {
          _waterIntake = water;
          _goal = water.goal;
        } else {
          _waterIntake = WaterIntake(glasses: 0, goal: _goal, date: widget.date);
        }
      });
    } catch (e) {
      print('Error loading water intake: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading water data: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _setGoal(int goal) async {
    if (_waterIntake == null) return;
    
    // Update UI immediately for responsiveness
    final newWater = WaterIntake(
      glasses: _waterIntake!.glasses,
      goal: goal,
      date: widget.date,
    );
    setState(() {
      _waterIntake = newWater;
      _goal = goal;
    });

    // Save to Supabase
    try {
      await _storageService.saveWaterIntake(newWater);
      // Reload to confirm save
      await _loadWaterIntake();
    } catch (e) {
      print('Error saving water goal: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving water goal: $e')),
        );
      }
    }
  }

  Future<void> _addGlass() async {
    if (_waterIntake == null) return;
    
    final newGlasses = _waterIntake!.glasses + 1;
    final newWater = WaterIntake(
      glasses: newGlasses,
      goal: _waterIntake!.goal,
      date: widget.date,
    );
    
    // Update UI immediately
    setState(() {
      _waterIntake = newWater;
    });

    // Save to Supabase
    try {
      await _storageService.saveWaterIntake(newWater);
      // Reload to confirm save
      await _loadWaterIntake();
    } catch (e) {
      print('Error adding glass: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding glass: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _waterIntake != null
        ? (_waterIntake!.glasses / _waterIntake!.goal).clamp(0.0, 1.0)
        : 0.0;
    
    return Scaffold(
      appBar: AppBar(title: const Text('Water Intake')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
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
