# Troubleshooting Guide

## If Data Still Doesn't Persist

### Step 1: Check Console Logs

When testing, open the Flutter console (terminal running `flutter run`).

**Look for these patterns:**

✅ **Good logs** (data should persist):
```
I/flutter: ✅ Water intake saved for 2026-01-06: 2/8
I/flutter: ✅ Mood saved for 2026-01-06: 😊 Happy
I/flutter: ✅ Todo saved: abc-123-def
```

❌ **Bad logs** (data won't persist):
```
I/flutter: ❌ Error saving water intake: User not logged in
I/flutter: ❌ Error saving mood: Permission denied
I/flutter: ❌ Error saving todo: UNIQUE constraint failed
```

---

### Step 2: Verify User is Logged In

**Problem**: "User not logged in" error

**Diagnosis**:
```dart
// In StorageService, _uid getter throws:
final userId = _client.auth.currentUser?.id;
if (userId == null) {
  throw Exception('User not logged in. _uid is null.');
}
```

**Fix**:
1. Ensure you're logged in when testing
2. Check LoginScreen works correctly
3. Verify AuthService.logout() is called properly

**Test**:
```dart
// In main.dart, add debug print:
print('User logged in: ${Supabase.instance.client.auth.currentUser?.id}');
```

---

### Step 3: Check Date Format

**Problem**: Data saved but wrong date queried

**Diagnosis**:
```dart
// Model toJson sends date as:
'date': date.toIso8601String().split('T')[0]  // Should be "2026-01-06"

// But if someone changed it to:
'date': date.toIso8601String()  // Wrong! Sends "2026-01-06T14:30:00Z"
```

**Fix**: Verify all models use `.split('T')[0]`

**Test**:
```dart
DateTime now = DateTime.now();
String dateStr = now.toIso8601String().split('T')[0];
print('Date format: $dateStr');  // Should print: 2026-01-06
```

---

### Step 4: Verify Upsert Keys

**Problem**: Data duplicates or overwrites incorrectly

**Diagnosis**:
```dart
// For water/mood/steps, MUST specify conflict key:
await _client
    .from('water')
    .upsert(row, onConflict: 'user_id,date');  // ✅ CORRECT

// If missing onConflict:
await _client.from('water').upsert(row);  // ❌ WRONG
```

**Fix**: Search for all `.upsert(` calls and verify:
- Water: `onConflict: 'user_id,date'` ✅
- Mood: `onConflict: 'user_id,date'` ✅
- Steps: `onConflict: 'user_id,date'` ✅
- Todos: No onConflict needed (upsert by id) ✅
- Workouts: No onConflict needed (upsert by id) ✅

---

### Step 5: Check Reload After Save

**Problem**: Save works but reload shows old data

**Diagnosis**:
```dart
// WRONG - no reload:
await _storageService.saveWaterIntake(water);
setState(() { _waterIntake = water; });  // ❌ Shows local object

// CORRECT - with reload:
await _storageService.saveWaterIntake(water);
await _loadWaterIntake();  // ✅ Reload from database
```

**Fix**: Verify every save method is followed by load

**Search for** in each screen:
```dart
await _storageService.save...()
await _load...()  // Should be next line
```

---

### Step 6: Check Error Handling

**Problem**: Silent failures, app shows data but database is empty

**Diagnosis**:
```dart
// WRONG - no error handling:
await _storageService.saveWaterIntake(water);

// CORRECT - with error handling:
try {
  await _storageService.saveWaterIntake(water);
  await _loadWaterIntake();
} catch (e) {
  print('Error: $e');
  ScaffoldMessenger.of(context).showSnackBar(...);
}
```

**Fix**: Wrap all save calls in try-catch

**Test**: Look at console for "Error:" messages

---

### Step 7: Verify Supabase Policies

**Problem**: "Permission denied" errors

**Diagnosis**:
```
❌ Error: new row violates row-level security policy for table "water"
```

**Fix**: Check Supabase console:
1. Go to SQL Editor
2. Check `auth.uid()` in policies
3. Verify user can read/write their own data

**Test policy**:
```sql
-- Should allow user to see only own data
SELECT * FROM water WHERE user_id = auth.uid();

-- Should allow user to write only own data
UPDATE water SET glasses = 5 WHERE user_id = auth.uid();
```

---

### Step 8: Check Network Connection

**Problem**: Errors after network changes

**Diagnosis**:
```
❌ Error: Failed to fetch (network error)
❌ Error: ETIMEDOUT
```

**Fix**:
1. Check internet connection
2. Try on different network
3. Check Supabase status (supabase.io/status)

**Test**:
```dart
// Simple connectivity test
try {
  await _client.from('water').select().limit(1);
  print('Network OK');
} catch (e) {
  print('Network error: $e');
}
```

---

### Step 9: Check Column Names

**Problem**: Data saves but columns are wrong

**Diagnosis**:
```dart
// Model sends camelCase:
'isCompleted': true  // ❌ WRONG

// But database expects snake_case:
'is_completed': true  // ✅ CORRECT
```

**Fix**: In all models, use snake_case in `toJson()`:
```dart
// WRONG
'isCompleted': isCompleted,
'userId': userId,

// CORRECT
'is_completed': isCompleted,
'user_id': userId,
```

---

### Step 10: Debug Dashboard Not Updating

**Problem**: Dashboard shows stale data after returning from screen

**Diagnosis**:
```dart
// WRONG - no reload on return:
onTap: () => Navigator.push(...)
         .then((_) => _loadData());  // This then() may not work reliably

// CORRECT - explicit helper:
onTap: () => _navigateToScreen(WaterScreen(...));

void _navigateToScreen(Widget screen) async {
  await Navigator.push(...);
  await _loadData();  // Guaranteed to reload
}
```

**Fix**: Use `_navigateToScreen()` helper method for all navigation

---

## Common Error Messages & Solutions

### "User not logged in"
```
❌ Error: User not logged in. _uid is null.

Cause: Calling save when user is not authenticated
Fix: 
1. Ensure LoginScreen works
2. Check AuthService login method
3. Verify user hasn't been logged out
```

### "Permission denied"
```
❌ Error: new row violates row-level security policy

Cause: Supabase policies don't allow this user's operation
Fix:
1. Check Supabase RLS policies
2. Verify user_id is set in row
3. Test policy in SQL Editor
```

### "UNIQUE constraint failed"
```
❌ Error: duplicate key value violates unique constraint

Cause: onConflict not specified for water/mood/steps
Fix:
1. Add onConflict: 'user_id,date' to upsert
2. Verify unique constraint in database
```

### "Column not found"
```
❌ Error: column "isCompleted" does not exist

Cause: Using camelCase instead of snake_case
Fix:
1. Change toJson() to use snake_case
2. Change fromJson() to use snake_case
3. Check column names in Supabase
```

### "Invalid date format"
```
❌ Error: invalid input syntax for type date

Cause: Date has time component (e.g., "2026-01-06T14:30:00Z")
Fix:
1. Change to date-only format: "2026-01-06"
2. Use .split('T')[0] in toJson()
```

### "No data returned"
```
Symptom: SELECT returns empty list even after save

Causes:
1. Wrong user_id - each user sees only own data
2. Wrong date - check _selectedDate vs database date
3. Data never saved - check for errors

Fix:
1. Print userId and selectedDate: print('$userId, $selectedDate');
2. Check Supabase console - is data actually there?
3. Look for error logs in console
```

---

## Testing Checklist

Use this to verify everything works:

### Basic Persistence
- [ ] Add water → Close app → Reopen → Data still there
- [ ] Update step goal → Close app → Reopen → Goal still there
- [ ] Select mood → Close app → Reopen → Mood still there
- [ ] Add todo → Close app → Reopen → Todo still there

### Cross-Date Data
- [ ] Set mood for today
- [ ] Go to yesterday - should be empty
- [ ] Go to tomorrow - should be empty
- [ ] Back to today - mood should still be there

### Error Handling
- [ ] Disconnect internet → Try to save → See error message
- [ ] Wrong password → Login screen shows error
- [ ] Permission denied → See SnackBar alert

### Dashboard Sync
- [ ] On dashboard, see old water value
- [ ] Go to water screen, change it
- [ ] Return to dashboard → New value shows
- [ ] Do this for steps, workouts, todos, mood

### Atomic Operations (Todos/Workouts)
- [ ] Add 3 todos
- [ ] Rapidly mark them complete
- [ ] All state saves correctly
- [ ] Delete one while adding another
- [ ] Both operations work

---

## Debug Mode Tips

### 1. Enable Verbose Logging

In `main.dart`:
```dart
void main() async {
  // Add this:
  debugPrintBeginFrameBanner = true;
  debugPrintEndFrameBanner = true;
  
  // ... rest of main
}
```

### 2. Check Supabase Console

Visit: https://supabase.com
1. Go to your project
2. Click "Table Editor"
3. Manually check if rows exist for your user
4. Check created_at timestamps

### 3. Add Debug Prints

In StorageService:
```dart
Future<void> saveWaterIntake(WaterIntake water) async {
  print('📝 Attempting to save water...');
  print('   user_id: $_uid');
  print('   date: ${_dateStr(water.date)}');
  print('   glasses: ${water.glasses}');
  
  try {
    // ... save code
    print('✅ Save successful');
  } catch (e) {
    print('❌ Save failed: $e');
    rethrow;
  }
}
```

### 4. Monitor Network Requests

Add this to see Supabase API calls:
```dart
// In main.dart, before Supabase.initialize:
import 'package:supabase_flutter/supabase_flutter.dart';

// Enable logging (development only)
// Note: Supabase client logging varies by version
```

### 5. Manually Test with Supabase CLI

```bash
# List all water entries for a user
supabase sql "SELECT * FROM water WHERE user_id = 'YOUR_USER_ID'"

# Check constraints
supabase sql "SELECT * FROM information_schema.table_constraints WHERE table_name='water'"
```

---

## Performance Issues

### Symptom: Slow Saves (>2 seconds)

**Causes**:
1. Poor network connection
2. Large list being saved (old pattern)
3. Multiple pending requests

**Fix**:
1. Check internet speed
2. Verify using individual saves (new pattern)
3. Check Supabase performance in console

### Symptom: Frequent Reloads

**Causes**:
1. Reloading too often (multiple navigations)
2. Screens not disposing properly

**Fix**:
1. Check `_navigateToScreen()` called once per navigation
2. Verify `dispose()` is implemented in all screens

---

## Success Indicators

When data persists correctly, you should see:

✅ Console shows: `✅ [Item] saved for [date]`
✅ Return from screen → Dashboard updates instantly
✅ Close app → Reopen → Data is there
✅ No error messages or SnackBar alerts
✅ Supabase console shows the data in tables
✅ Different dates show different data
✅ Different users see different data

---

**If you're still having issues:**

1. **Check all 10 steps above systematically**
2. **Look at console logs for error messages**
3. **Check Supabase console** - is data actually saved?
4. **Verify** all screens use the reload pattern
5. **Test** with fresh user account
6. **Restart** Flutter app completely (not just hot reload)

Most persistence issues are one of these causes:
- ❌ Missing `onConflict` key
- ❌ No reload after save
- ❌ Silent errors (no error handling)
- ❌ Wrong date format
- ❌ User not logged in
- ❌ Supabase policies blocking saves

Good luck! 🚀
