import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    final prefs = await SharedPreferences.getInstance();
    _storageService = StorageService(prefs);
    await _loadStepData();
  }

  Future<void> _loadStepData() async {
    final steps = await _storageService.getStepData(widget.date);
    setState(() {
      _stepData = steps ?? StepData(steps: 0, goal: _goal, date: widget.date);
      _stepsController.text = _stepData!.steps.toString();
    });
  }

  Future<void> _setGoal(int goal) async {
    _goal = goal;
    if (_stepData != null) {
      _stepData = StepData(
        steps: _stepData!.steps,
        goal: goal,
        date: widget.date,
      );
      await _storageService.saveStepData(_stepData!);
      setState(() {});
    }
  }

  Future<void> _updateSteps() async {
    final steps = int.tryParse(_stepsController.text) ?? 0;
    _stepData = StepData(
      steps: steps,
      goal: _stepData?.goal ?? _goal,
      date: widget.date,
    );
    await _storageService.saveStepData(_stepData!);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final progress = _stepData != null
        ? (_stepData!.steps / _stepData!.goal).clamp(0.0, 1.0)
        : 0.0;
    return Scaffold(
      appBar: AppBar(title: const Text('Step Counter')),
      body: Padding(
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
