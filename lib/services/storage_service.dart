import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout.dart';
import '../models/todo.dart';
import '../models/mood.dart';
import '../models/water.dart';
import '../models/step.dart';

class StorageService {
  final SharedPreferences prefs;

  StorageService(this.prefs);

  // Workouts
  Future<List<Workout>> getWorkouts(DateTime date) async {
    final key = 'workouts_${date.toIso8601String().split('T')[0]}';
    final workoutsJson = prefs.getStringList(key) ?? [];
    return workoutsJson
        .map((json) => Workout.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> saveWorkouts(DateTime date, List<Workout> workouts) async {
    final key = 'workouts_${date.toIso8601String().split('T')[0]}';
    final workoutsJson = workouts.map((w) => jsonEncode(w.toJson())).toList();
    await prefs.setStringList(key, workoutsJson);
  }

  // Todos
  Future<List<Todo>> getTodos(DateTime date) async {
    final key = 'todos_${date.toIso8601String().split('T')[0]}';
    final todosJson = prefs.getStringList(key) ?? [];
    return todosJson.map((json) => Todo.fromJson(jsonDecode(json))).toList();
  }

  Future<void> saveTodos(DateTime date, List<Todo> todos) async {
    final key = 'todos_${date.toIso8601String().split('T')[0]}';
    final todosJson = todos.map((t) => jsonEncode(t.toJson())).toList();
    await prefs.setStringList(key, todosJson);
  }

  // Mood
  Future<Mood?> getMood(DateTime date) async {
    final key = 'mood_${date.toIso8601String().split('T')[0]}';
    final moodJson = prefs.getString(key);
    return moodJson != null ? Mood.fromJson(jsonDecode(moodJson)) : null;
  }

  Future<void> saveMood(Mood mood) async {
    final key = 'mood_${mood.date.toIso8601String().split('T')[0]}';
    await prefs.setString(key, jsonEncode(mood.toJson()));
  }

  // Water
  Future<WaterIntake?> getWaterIntake(DateTime date) async {
    final key = 'water_${date.toIso8601String().split('T')[0]}';
    final waterJson = prefs.getString(key);
    return waterJson != null
        ? WaterIntake.fromJson(jsonDecode(waterJson))
        : null;
  }

  Future<void> saveWaterIntake(WaterIntake water) async {
    final key = 'water_${water.date.toIso8601String().split('T')[0]}';
    await prefs.setString(key, jsonEncode(water.toJson()));
  }

  // Steps
  Future<StepData?> getStepData(DateTime date) async {
    final key = 'steps_${date.toIso8601String().split('T')[0]}';
    final stepsJson = prefs.getString(key);
    return stepsJson != null ? StepData.fromJson(jsonDecode(stepsJson)) : null;
  }

  Future<void> saveStepData(StepData steps) async {
    final key = 'steps_${steps.date.toIso8601String().split('T')[0]}';
    await prefs.setString(key, jsonEncode(steps.toJson()));
  }
}
