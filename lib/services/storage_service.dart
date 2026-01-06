import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/workout.dart';
import '../models/todo.dart';
import '../models/mood.dart';
import '../models/water.dart';
import '../models/step.dart';

class StorageService {
  final SupabaseClient _client = Supabase.instance.client;

  StorageService();

  String? get _uid => _client.auth.currentUser?.id;

  // Workouts
  Future<List<Workout>> getWorkouts(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final res = await _client
        .from('workouts')
        .select()
        .eq('user_id', _uid)
        .eq('date', dateStr)
        .order('created_at', ascending: false)
        .execute();
    if (res.data == null) return [];
    final data = res.data as List<dynamic>;
    return data.map((m) => Workout.fromJson(Map<String, dynamic>.from(m))).toList();
  }

  Future<void> saveWorkouts(DateTime date, List<Workout> workouts) async {
    final dateStr = date.toIso8601String().split('T')[0];
    // Upsert each workout with user_id and date
    for (final w in workouts) {
      final row = w.toJson();
      row['user_id'] = _uid;
      row['date'] = dateStr;
      await _client.from('workouts').upsert(row).execute();
    }
  }

  // Todos
  Future<List<Todo>> getTodos(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final res = await _client
        .from('todos')
        .select()
        .eq('user_id', _uid)
        .eq('date', dateStr)
        .order('created_at', ascending: false)
        .execute();
    if (res.data == null) return [];
    final data = res.data as List<dynamic>;
    return data.map((m) => Todo.fromJson(Map<String, dynamic>.from(m))).toList();
  }

  Future<void> saveTodos(DateTime date, List<Todo> todos) async {
    final dateStr = date.toIso8601String().split('T')[0];
    for (final t in todos) {
      final row = t.toJson();
      row['user_id'] = _uid;
      row['date'] = dateStr;
      await _client.from('todos').upsert(row).execute();
    }
  }

  // Mood
  Future<Mood?> getMood(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final res = await _client
        .from('moods')
        .select()
        .eq('user_id', _uid)
        .eq('date', dateStr)
        .limit(1)
        .execute();
    if (res.data == null) return null;
    final data = res.data as List<dynamic>;
    if (data.isEmpty) return null;
    return Mood.fromJson(Map<String, dynamic>.from(data.first));
  }

  Future<void> saveMood(Mood mood) async {
    final dateStr = mood.date.toIso8601String().split('T')[0];
    final row = mood.toJson();
    row['user_id'] = _uid;
    row['date'] = dateStr;
    await _client.from('moods').upsert(row).execute();
  }

  // Water
  Future<WaterIntake?> getWaterIntake(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final res = await _client
        .from('water')
        .select()
        .eq('user_id', _uid)
        .eq('date', dateStr)
        .limit(1)
        .execute();
    if (res.data == null) return null;
    final data = res.data as List<dynamic>;
    if (data.isEmpty) return null;
    return WaterIntake.fromJson(Map<String, dynamic>.from(data.first));
  }

  Future<void> saveWaterIntake(WaterIntake water) async {
    final dateStr = water.date.toIso8601String().split('T')[0];
    final row = water.toJson();
    row['user_id'] = _uid;
    row['date'] = dateStr;
    await _client.from('water').upsert(row).execute();
  }

  // Steps
  Future<StepData?> getStepData(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final res = await _client
        .from('steps')
        .select()
        .eq('user_id', _uid)
        .eq('date', dateStr)
        .limit(1)
        .execute();
    if (res.data == null) return null;
    final data = res.data as List<dynamic>;
    if (data.isEmpty) return null;
    return StepData.fromJson(Map<String, dynamic>.from(data.first));
  }

  Future<void> saveStepData(StepData steps) async {
    final dateStr = steps.date.toIso8601String().split('T')[0];
    final row = steps.toJson();
    row['user_id'] = _uid;
    row['date'] = dateStr;
    await _client.from('steps').upsert(row).execute();
  }
}
