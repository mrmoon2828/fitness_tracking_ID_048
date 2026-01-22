# Architecture & Data Flow Diagrams

## 1. Save & Reload Flow (Single Item)

```
User Action (Add Water)
        ↓
    [Screen]
        ↓
setState() → UI shows update immediately (optimistic)
        ↓
    [StorageService.saveWaterIntake()]
        ↓
    [Supabase API]
        ├─ Check auth: user_id exists? ✅
        ├─ Validate data: date format OK? ✅
        ├─ UPSERT water table
        │  - WHERE (user_id = X AND date = Y)
        │  - SET glasses, goal
        └─ Conflict resolution: onConflict: 'user_id,date'
        ↓
    Success? ✅
        ├─ Log: "✅ Water saved"
        └─ Return to screen
        ↓
    [Screen catches result]
        ↓
    _loadWaterIntake() ← Reload to verify
        ↓
    [Supabase API]
        └─ SELECT * FROM water
           WHERE user_id = X AND date = Y
           LIMIT 1
        ↓
    Get fresh data from database ✅
        ↓
    setState() → UI shows verified data
        ↓
    Done! Data is now:
    - Saved to database ✅
    - Verified by reload ✅
    - Displayed on screen ✅
```

---

## 2. List Operations (Todos)

### ❌ OLD (WRONG) - Bulk List Save
```
Add Todo
  ↓
_todos.add(newTodo)
  ↓
saveTodos(date, _todos)  ← Save ENTIRE list (5 todos)
  ↓
UPSERT todos VALUES (...), (...), (...), (...), (...)
  ↓
Loop through list:
  - Todo 1 saves ✅
  - Todo 2 saves ✅
  - Todo 3 saves ✅
  - Todo 4 FAILS ❌ (maybe auth error)
  - Todo 5 never happens
  ↓
Result: Inconsistent state
- Todos 1-3 saved
- Todo 4 failed
- Todo 5 never sent
- User doesn't know ❌
```

### ✅ NEW (CORRECT) - Individual Item Save
```
Add Todo
  ↓
_todos.add(newTodo)
  ↓
setState() → Show on UI immediately
  ↓
saveTodo(newTodo)  ← Save ONE todo
  ↓
UPSERT todos VALUES (...)
  ↓
Success? ✅ Log: "✅ Todo saved"
  ↓
_loadTodos() ← Reload to verify
  ↓
SELECT * FROM todos WHERE user_id = X AND date = Y
  ↓
Get fresh list from database
  ↓
setState() → UI shows verified list ✅

Later operations are independent:
- Toggle todo 2 → saveTodo(todo2) → loadTodos()
- Delete todo 5 → deleteTodo(id5) → loadTodos()
- Each operation atomic ✅
```

---

## 3. Dashboard Sync Pattern

```
DashboardScreen
     ↓
  initState()
     ↓
  _initServices()
     ↓
  _loadData() ← Load initial data for today
     ↓
  setState() → Display water, steps, workouts
     ↓
  User taps Water card
     ↓
  _navigateToScreen(WaterScreen)
     ↓
  Navigator.push(WaterScreen)
     ↓
  WaterScreen opens
     ↓
  User: Add glass, change goal
     ↓
  WaterScreen: savWaterIntake() → loadWaterIntake()
     ↓
  User: Back button or done
     ↓
  Navigator.pop()
     ↓
  Back to Dashboard
     ↓
  CRITICAL: _loadData() ← 🔥 Reload dashboard
     ↓
  setState() → Water now shows new value ✅
     ↓
  Dashboard is SYNCED!
```

---

## 4. Date Format Flow

```
DateTime in Dart (Runtime)
  ↓
  DateTime.now() = 2026-01-06T14:30:00.000Z (full timestamp)
  ↓
toJson() calls toIso8601String().split('T')[0]
  ↓
Convert to String: "2026-01-06" (date only)
  ↓
Send to Supabase
  ↓
Database DATE column accepts: "2026-01-06" ✅
  ↓
(If we sent full ISO string: "2026-01-06T14:30:00Z" ❌ Parse error)
  ↓
Retrieve from Supabase: "2026-01-06"
  ↓
fromJson() calls DateTime.parse("2026-01-06")
  ↓
Convert back to DateTime: 2026-01-06T00:00:00.000Z ✅
  ↓
Display on screen: "1/6/2026" ✅
```

---

## 5. Upsert Conflict Resolution

```
Scenario: User has already entered water for today

First save (same day):
  Row exists? NO
  ↓
  INSERT INTO water (user_id, date, glasses, goal)
  VALUES ('user123', '2026-01-06', 2, 8)
  ↓
  Row created ✅

Second save (same day, user adds more):
  Row exists? YES (user_id='user123', date='2026-01-06')
  ↓
  onConflict: 'user_id,date' triggered
  ↓
  UPDATE water
  SET glasses = 3, goal = 8
  WHERE user_id = 'user123' AND date = '2026-01-06'
  ↓
  Row updated ✅
  (Not duplicated, not replaced)

Without onConflict:
  ↓
  Would INSERT again
  ↓
  Database error: UNIQUE constraint violation ❌
  ↓
  Or silently fails ❌
```

---

## 6. Error Flow

```
Screen: _addGlass()
  ↓
Try:
  ↓
  Create new WaterIntake object
  ↓
  setState() → Optimistic UI update
  ↓
  await _storageService.saveWaterIntake()
  ↓
  StorageService:
    ├─ Check user_id (null?) → throw Exception
    ├─ Prepare row
    ├─ Call Supabase upsert
    ├─ Supabase error? → catch, print "❌ Error: ..."
    └─ rethrow to screen
  ↓
  Back to screen:
    ├─ await _loadWaterIntake() ← Verify save
    └─ Success? → Display verified data
  ↓
Catch (error):
  ↓
  print("Error: $error") → Console log ✅
  ↓
  ScaffoldMessenger.showSnackBar()
  → User sees: "Error: User not logged in" ✅
  ↓
  App doesn't crash ✅
```

---

## 7. Data Persistence Lifecycle

```
App Restart
  ↓
DashboardScreen initState()
  ↓
_loadData()
  ↓
Queries Supabase for today's data:
  - SELECT * FROM water WHERE user_id = X AND date = TODAY
  - SELECT * FROM steps WHERE user_id = X AND date = TODAY
  - SELECT * FROM moods WHERE user_id = X AND date = TODAY
  - SELECT * FROM todos WHERE user_id = X AND date = TODAY
  - SELECT * FROM workouts WHERE user_id = X AND date = TODAY
  ↓
Supabase returns all rows ✅
  ↓
Models parse JSON to objects:
  - WaterIntake.fromJson()
  - StepData.fromJson()
  - Mood.fromJson()
  - etc.
  ↓
setState() updates local state
  ↓
UI rendered with fresh data ✅
  ↓
All previous data is recovered! ✅
```

---

## 8. Complete Screen Lifecycle

```
Screen Created:
  @override
  void initState() {
    _storageService = StorageService();
    _loadData();  ← Load initial
  }

        ↓ (User interacts)

User Action (e.g., add glass):
  _addGlass() {
    setState({ _data = new });  ← Optimistic
    try {
      await save();  ← To database
      await load();  ← Verify
    } catch (e) {
      show error;
    }
  }

        ↓ (Another screen navigated to)

Screen Paused:
  Widget tree still in memory
  But not rendering

        ↓ (Back to this screen)

Screen Resumed:
  initState() NOT called again (still in memory)
  But dashboard handles reload in its
  _navigateToScreen() method

        ↓ (Screen disposed)

@override
void dispose() {
  controller.dispose();
  super.dispose();
}

  ↓
Clean up resources ✅
Remove from memory ✅
```

---

## 9. Database Schema Relationships

```
Supabase Database:

┌─────────────────┐
│  users (auth)   │
│  id (PK)        │
└────────┬────────┘
         │
    ┌────┴──────────────────┬──────────────┬────────────┐
    │                       │              │            │
┌───┴────────────────┐  ┌──┴──────────┐ ┌─┴────────┐ ┌─┴────────────┐
│ water              │  │ steps       │ │ moods    │ │ todos        │
├────────────────────┤  ├─────────────┤ ├──────────┤ ├──────────────┤
│ id (PK)            │  │ id (PK)     │ │ id (PK)  │ │ id (PK)      │
│ user_id (FK)       │  │ user_id (FK)│ │user_id(FK)│ │ user_id (FK) │
│ date (UNIQUE+FK)   │  │date(UNIQUE+FK)│date(UNQ+FK)│ │ date (FK)    │
│ glasses            │  │ steps       │ │ mood     │ │ task         │
│ goal               │  │ goal        │ │          │ │ is_completed │
└────────────────────┘  └─────────────┘ └──────────┘ └──────────────┘
   (one per date)         (one per date) (one perdate) (many per date)


┌─────────────────────────────────────┐
│ workouts                            │
├─────────────────────────────────────┤
│ id (PK)                             │
│ user_id (FK)                        │
│ date (FK)                           │
│ name                                │
│ duration                            │
│ notes                               │
└─────────────────────────────────────┘
   (many per date)
```

---

## 10. State Management Flow

```
LocalState (in-memory during session):
  _waterIntake = WaterIntake(glasses: 3, goal: 8, date: today)
  ↓
  Display on UI ✅
  ↓
  App closed → Lost ❌
  ↓
  But also stored in Supabase:

Supabase (persistent):
  water table:
  - user_id: 'abc123'
  - date: '2026-01-06'
  - glasses: 3
  - goal: 8
  ↓
  App reopened → Load from here ✅
  ↓
  LocalState recreated ✅
  ↓
  Cycle repeats...
```

---

**Key Insight**: The reload-after-save pattern ensures:
1. Optimistic UI (fast)
2. Server verification (reliable)
3. Data persistence (durable)
4. Error handling (resilient)

All working together! 🎯
