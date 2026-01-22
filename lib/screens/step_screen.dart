import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/step.dart';

class StepScreen extends StatefulWidget {
  final DateTime date;

  const StepScreen({super.key, required this.date});

  @override
  State<StepScreen> createState() => _StepScreenState();
}

class _StepScreenState extends State<StepScreen> {
  late StorageService _storageService;
  StepData? _stepData;
  int _goal = 10000;
  final _stepsController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    _storageService = StorageService();
    await _loadStepData();
  }

  Future<void> _loadStepData() async {
    setState(() => _isLoading = true);
    try {
      final steps = await _storageService.getStepData(widget.date);
      setState(() {
        if (steps != null) {
          _stepData = steps;
          _goal = steps.goal;
          _stepsController.text = steps.steps.toString();
        } else {
          _stepData = StepData(steps: 0, goal: _goal, date: widget.date);
          _stepsController.text = '0';
        }
      });
    } catch (e) {
      print('Error loading step data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading step data: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _setGoal(int goal) async {
    if (_stepData == null) return;
    
    // Update UI immediately
    final newSteps = StepData(
      steps: _stepData!.steps,
      goal: goal,
      date: widget.date,
    );
    setState(() {
      _stepData = newSteps;
      _goal = goal;
    });

    // Save to Supabase
    try {
      await _storageService.saveStepData(newSteps);
      // Reload to confirm save
      await _loadStepData();
    } catch (e) {
      print('Error saving step goal: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving step goal: $e')),
        );
      }
    }
  }

  Future<void> _updateSteps() async {
    final steps = int.tryParse(_stepsController.text) ?? 0;
    final newSteps = StepData(
      steps: steps,
      goal: _stepData?.goal ?? _goal,
      date: widget.date,
    );
    
    // Update UI immediately
    setState(() {
      _stepData = newSteps;
    });

    // Save to Supabase
    try {
      await _storageService.saveStepData(newSteps);
      // Reload to confirm save
      await _loadStepData();
    } catch (e) {
      print('Error updating steps: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating steps: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _stepsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _stepData != null
        ? (_stepData!.steps / _stepData!.goal).clamp(0.0, 1.0)
        : 0.0;
    
    return Scaffold(
      appBar: AppBar(title: const Text('Step Counter')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Daily Goal: $_goal steps'),
                  Slider(
                    value: _goal.toDouble(),
                    min: 1000,
                    max: 50000,
                    divisions: 49,
                    label: _goal.toString(),
                    onChanged: (value) => _setGoal(value.toInt()),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _stepsController,
                    decoration: const InputDecoration(labelText: 'Steps Taken'),
                    keyboardType: TextInputType.number,
                    onSubmitted: (_) => _updateSteps(),
                  ),
                  ElevatedButton(
                    onPressed: _updateSteps,
                    child: const Text('Update Steps'),
                  ),
                  const SizedBox(height: 20),
                  Text('${_stepData?.steps ?? 0} / $_goal steps'),
                  LinearProgressIndicator(value: progress),
                ],
              ),
            ),
    );
  }
}
