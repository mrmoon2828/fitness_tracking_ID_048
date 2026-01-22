# Code Patterns Used in Persistence Fixes

## Pattern 1: Proper Upsert for Single-Row-Per-Date Items

Used for: **Mood**, **Water Intake**, **Step Data**

```dart
// In StorageService
Future<void> saveWaterIntake(WaterIntake water) async {
  final dateStr = _dateStr(water.date);  // Format: YYYY-MM-DD
  final userId = _uid;  // Current logged-in user

  try {
    final row = water.toJson();
    row['user_id'] = userId;      // Always set user_id
    row['date'] = dateStr;        // Always set date

    // 🔥 KEY: Use (user_id, date) as conflict resolution
    // This ensures exactly one row per user per date
    await _client
        .from('water')
        .upsert(row, onConflict: 'user_id,date');
    
    print('✅ Water intake saved for ${dateStr}: ${water.glasses}/${water.goal}');
  } catch (e) {
    print('❌ Error saving water intake: $e');
    rethrow;  // Let caller handle
  }
}

// In Screen
Future<void> _addGlass() async {
  if (_waterIntake == null) return;
  
  final newWater = WaterIntake(
    glasses: _waterIntake!.glasses + 1,
    goal: _waterIntake!.goal,
    date: widget.date,
  );
  
  // Step 1: Optimistic UI update
  setState(() { _waterIntake = newWater; });

  try {
    // Step 2: Save to Supabase
    await _storageService.saveWaterIntake(newWater);
    
    // Step 3: Reload to confirm
    await _loadWaterIntake();
  } catch (e) {
    print('Error adding glass: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  }
}
```

**Why this works:**
- `onConflict: 'user_id,date'` tells Supabase: "If a row with this user_id and date exists, update it; otherwise insert"
- No race conditions
- Atomic operations
- Works across app reloads

---

## Pattern 2: Individual Item Operations

Used for: **Todos**, **Workouts**

### ❌ WRONG (Old Pattern)
```dart
// Problem: Save entire list every time
Future<void> saveTodos(DateTime date, List<Todo> todos) async {
  for (final t in todos) {
    await _client.from('todos').upsert(...).execute();
  }
  // If app crashes mid-loop, data is inconsistent
}

// Screen usage
_todos.add(newTodo);
await _storageService.saveTodos(widget.date, _todos);  // Saves ALL todos
```

### ✅ CORRECT (New Pattern)
```dart
// Solution: Save individual items
Future<void> saveTodo(Todo todo) async {
  final userId = _uid;
  final dateStr = _dateStr(todo.date);

  try {
    final row = todo.toJson();
    row['user_id'] = userId;
    row['date'] = dateStr;

    // Upsert by ID (primary key)
    await _client.from('todos').upsert(row);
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

// Screen usage
Future<void> _addTodo() async {
  final todo = Todo(...);
  setState(() { _todos.add(todo); });

  try {
    await _storageService.saveTodo(todo);  // Save ONE todo
    await _loadTodos();  // Reload to confirm
  } catch (e) {
    // Show error
  }
}
```

**Benefits:**
- Atomic operations (each todo is independent)
- Can delete individual items without affecting others
- Better error handling (one failure doesn't cascade)
- Easier to debug

---

## Pattern 3: Reload-After-Save

Used in: **All screens**

```dart
// Step 1: Define a load method
Future<void> _loadData() async {
  setState(() => _isLoading = true);
  try {
    final data = await _storageService.getData(widget.date);
    setState(() { _data = data; });
  } catch (e) {
    print('Error loading: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  } finally {
    setState(() => _isLoading = false);
  }
}

// Step 2: Call load on init
@override
void initState() {
  super.initState();
  _initService();  // Creates StorageService
}

Future<void> _initService() async {
  _storageService = StorageService();
  await _loadData();  // Load initial data
}

// Step 3: Call load after every save
Future<void> _saveData(newData) async {
  // Update UI
  setState(() { _data = newData; });

  try {
    // Save
    await _storageService.save(newData);
    
    // Reload to confirm
    await _loadData();  // 🔥 KEY STEP
  } catch (e) {
    handleError(e);
  }
}
```

**Why reload?**
- Confirms data actually saved to Supabase
- Handles sync issues automatically
- Ensures UI always shows latest from server
- Catches permission errors early

---

## Pattern 4: Dashboard Re-sync on Navigation

```dart
// Define navigation helper
void _navigateToScreen(Widget screen) async {
  // Push screen
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => screen),
  );
  
  // When returning, reload dashboard data
  await _loadData();  // 🔥 KEY
}

// Use helper for all navigations
onTap: () => _navigateToScreen(WaterScreen(date: _selectedDate)),
```

**Why?**
- User may have changed water goal in WaterScreen
- Step count might have been updated
- Mood might be new/changed
- Dashboard needs to reflect these changes
- Without this, dashboard shows stale data

---

## Pattern 5: Date Handling

```dart
// Consistent date formatting
String _dateStr(DateTime date) => 
  date.toIso8601String().split('T')[0];  // YYYY-MM-DD only

// In model toJson()
Map<String, dynamic> toJson() => {
  'glasses': glasses,
  'goal': goal,
  'date': date.toIso8601String().split('T')[0],  // ✅ YYYY-MM-DD
  // NOT 'date': date.toIso8601String()  // ❌ Has time component
};

// In model fromJson()
factory WaterIntake.fromJson(Map<String, dynamic> json) => WaterIntake(
  glasses: json['glasses'],
  goal: json['goal'],
  date: DateTime.parse(json['date']),  // ✅ Works with YYYY-MM-DD
);
```

**Why?**
- Database DATE columns expect YYYY-MM-DD format
- DateTime.parse() handles YYYY-MM-DD correctly
- Full ISO strings (with time) cause parsing errors or mismatch

---

## Pattern 6: Error Handling

```dart
// In StorageService
Future<void> save(Item item) async {
  try {
    // Validate
    if (_client.auth.currentUser == null) {
      throw Exception('User not logged in');
    }
    
    // Execute
    final row = item.toJson();
    row['user_id'] = _uid;
    await _client.from('items').upsert(row);
    
    // Log success
    print('✅ Item saved: ${item.id}');
  } catch (e) {
    // Log error
    print('❌ Error saving item: $e');
    
    // Rethrow so caller can handle
    rethrow;
  }
}

// In Screen
try {
  await _storageService.save(item);
  await _loadData();  // Reload
} catch (e) {
  print('Caught in screen: $e');
  
  // Show to user
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Error: $e')),
  );
}
```

**Why two-level error handling?**
1. Service logs for debugging
2. Screen shows to user
3. Errors visible in console AND to user

---

## Pattern 7: Loading States

```dart
bool _isLoading = false;

Future<void> _loadData() async {
  setState(() => _isLoading = true);  // Show spinner
  try {
    final data = await _storageService.getData();
    setState(() { _data = data; });
  } catch (e) {
    handleError(e);
  } finally {
    setState(() => _isLoading = false);  // Hide spinner
  }
}

@override
Widget build(BuildContext context) {
  return _isLoading
      ? const Center(child: CircularProgressIndicator())
      : buildContent();
}
```

**Why?**
- Users see app is working (not frozen)
- Prevents multiple rapid taps
- Professional UX

---

## Pattern 8: Proper Disposal

```dart
class MyScreen extends StatefulWidget {
  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  final _controller = TextEditingController();
  
  @override
  void dispose() {
    _controller.dispose();  // Clean up resources
    super.dispose();
  }
}
```

**Why?**
- Prevents memory leaks
- Stops listeners when screen closes
- Prevents errors after dispose

---

## Summary: The Complete Flow

```
1. Screen init
   ↓
2. Create StorageService
   ↓
3. Call _loadData() - fetch from Supabase
   ↓
4. setState() with data - display to user
   ↓
5. User makes change (add water, update mood, etc.)
   ↓
6. setState() immediately - optimistic UI update
   ↓
7. Call _storageService.save() - send to Supabase
   ↓
8. Call _loadData() - reload from Supabase
   ↓
9. setState() with fresh data - confirm save worked
   ↓
10. If error, show SnackBar - user sees problem
   ↓
11. On navigate away or close - call dispose()
   ↓
12. Dashboard reloads - sees all changes
```

This ensures **reliable, persistent, synced data** every time! ✅
