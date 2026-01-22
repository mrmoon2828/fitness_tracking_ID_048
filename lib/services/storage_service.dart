import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/workout.dart';
import '../models/todo.dart';
import '../models/mood.dart';
import '../models/water.dart';
import '../models/step.dart';

class StorageService {
  final SupabaseClient _client = Supabase.instance.client;

  StorageService();

  // Make sure we never silently use a null user_id
  String get _uid {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('User not logged in. _uid is null.');
    }
    return userId;
  }

  String _dateStr(DateTime date) => date.toIso8601String().split('T')[0];

  // ------------- WORKOUTS (one per user per id, associated to a date) -------------
  Future<List<Workout>> getWorkouts(DateTime date) async {
    final dateStr = _dateStr(date);
    try {
      final res = await _client
          .from('workouts')
          .select()
          .eq('user_id', _uid)
          .eq('date', dateStr)
          .order('created_at', ascending: false);

      if (res.isEmpty) return [];
      
      // Explicitly handle the response as List<dynamic>
      final List<dynamic> dynamicList = res as List<dynamic>;
      final List<Workout> workouts = dynamicList
          .map((m) => Workout.fromJson(Map<String, dynamic>.from(m as Map<dynamic, dynamic>)))
          .toList();
      
      return workouts;
    } catch (e) {
      print('❌ Error fetching workouts: $e');
      rethrow;
    }
  }

  Future<void> saveWorkout(Workout workout) async {
    final dateStr = _dateStr(workout.date);
    final userId = _uid;

    try {
      final row = workout.toJson();
      row['user_id'] = userId;
      row['date'] = dateStr;

      // Upsert using id as the primary key
      final res = await _client.from('workouts').upsert(row);
      print('✅ Workout saved: ${workout.id}');
    } catch (e) {
      print('❌ Error saving workout: $e');
      rethrow;
    }
  }

  Future<void> deleteWorkout(String workoutId) async {
    try {
      await _client.from('workouts').delete().eq('id', workoutId);
      print('✅ Workout deleted: $workoutId');
    } catch (e) {
      print('❌ Error deleting workout: $e');
      rethrow;
    }
  }

  // ------------- TODOS (one per user per id, associated to a date) -------------
  Future<List<Todo>> getTodos(DateTime date) async {
    final dateStr = _dateStr(date);
    try {
      final res = await _client
          .from('todos')
          .select()
          .eq('user_id', _uid)
          .eq('date', dateStr)
          .order('created_at', ascending: false);

      if (res.isEmpty) return [];
      
      // Explicitly handle the response as List<dynamic>
      final List<dynamic> dynamicList = res as List<dynamic>;
      final List<Todo> todos = dynamicList
          .map((m) => Todo.fromJson(Map<String, dynamic>.from(m as Map<dynamic, dynamic>)))
          .toList();
      
      return todos;
    } catch (e) {
      print('❌ Error fetching todos: $e');
      rethrow;
    }
  }

  Future<void> saveTodo(Todo todo) async {
    final dateStr = _dateStr(todo.date);
    final userId = _uid;

    try {
      final row = todo.toJson();
      row['user_id'] = userId;
      row['date'] = dateStr;

      // Upsert using id as the primary key
      final res = await _client.from('todos').upsert(row);
      print('✅ Todo saved: ${todo.id}');
    } catch (e) {
      print('❌ Error saving todo: $e');
      rethrow;
    }
  }

  Future<void> deleteTodo(String todoId) async {
    try {
      await _client.from('todos').delete().eq('id', todoId);
      print('✅ Todo deleted: $todoId');
    } catch (e) {
      print('❌ Error deleting todo: $e');
      rethrow;
    }
  }

  // ------------- MOOD (one per user per date) - UPSERT by (user_id, date) -----------
  Future<Mood?> getMood(DateTime date) async {
    final dateStr = _dateStr(date);
    try {
      final res = await _client
          .from('moods')
          .select()
          .eq('user_id', _uid)
          .eq('date', dateStr)
          .limit(1);

      if (res.isEmpty) return null;
      return Mood.fromJson(Map<String, dynamic>.from(res.first));
    } catch (e) {
      print('❌ Error fetching mood: $e');
      rethrow;
    }
  }

  Future<void> saveMood(Mood mood) async {
    final dateStr = _dateStr(mood.date);
    final userId = _uid;

    try {
      final row = mood.toJson();
      row['user_id'] = userId;
      row['date'] = dateStr;

      // 🔥 IMPORTANT: tell Supabase to use (user_id,date) as conflict key
      // This ensures one row per user per date
      final res = await _client
          .from('moods')
          .upsert(row, onConflict: 'user_id,date');
      print('✅ Mood saved for ${dateStr}: ${mood.mood}');
    } catch (e) {
      print('❌ Error saving mood: $e');
      rethrow;
    }
  }

  // ------------- WATER (one per user per date) - UPSERT by (user_id, date) -----------
  Future<WaterIntake?> getWaterIntake(DateTime date) async {
    final dateStr = _dateStr(date);
    try {
      final res = await _client
          .from('water')
          .select()
          .eq('user_id', _uid)
          .eq('date', dateStr)
          .limit(1);

      if (res.isEmpty) return null;
      return WaterIntake.fromJson(Map<String, dynamic>.from(res.first));
    } catch (e) {
      print('❌ Error fetching water intake: $e');
      rethrow;
    }
  }

  Future<void> saveWaterIntake(WaterIntake water) async {
    final dateStr = _dateStr(water.date);
    final userId = _uid;

    try {
      final row = water.toJson();
      row['user_id'] = userId;
      row['date'] = dateStr;

      // 🔥 IMPORTANT FIX: Use (user_id, date) as conflict key
      // This ensures one row per user per date
      final res = await _client
          .from('water')
          .upsert(row, onConflict: 'user_id,date');
      print('✅ Water intake saved for ${dateStr}: ${water.glasses}/${water.goal}');
    } catch (e) {
      print('❌ Error saving water intake: $e');
      rethrow;
    }
  }

  // ------------- STEPS (one per user per date) - UPSERT by (user_id, date) -----------
  Future<StepData?> getStepData(DateTime date) async {
    final dateStr = _dateStr(date);
    try {
      final res = await _client
          .from('steps')
          .select()
          .eq('user_id', _uid)
          .eq('date', dateStr)
          .limit(1);

      if (res.isEmpty) return null;
      return StepData.fromJson(Map<String, dynamic>.from(res.first));
    } catch (e) {
      print('❌ Error fetching step data: $e');
      rethrow;
    }
  }

  Future<void> saveStepData(StepData steps) async {
    final dateStr = _dateStr(steps.date);
    final userId = _uid;

    try {
      final row = steps.toJson();
      row['user_id'] = userId;
      row['date'] = dateStr;

      // 🔥 IMPORTANT FIX: Use (user_id, date) as conflict key
      // This ensures one row per user per date
      final res = await _client
          .from('steps')
          .upsert(row, onConflict: 'user_id,date');
      print('✅ Step data saved for ${dateStr}: ${steps.steps}/${steps.goal}');
    } catch (e) {
      print('❌ Error saving step data: $e');
      rethrow;
    }
  }
}
