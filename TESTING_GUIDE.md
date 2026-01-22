# Testing & Verification Guide

## 🧪 Complete Testing Procedures

Follow these exact steps to verify all persistence fixes work correctly.

---

## Test 1: Water Intake Persistence

### Setup
```
App: Fresh start or logged in
Date: Today (January 6, 2026)
```

### Steps
1. Tap "Water Intake" card on dashboard
2. Add 3 glasses (tap "Add a Glass" button 3 times)
3. Change daily goal to 12 (use slider)
4. Observe: UI shows 3/12 ✅
5. **Force close app** (kill process, don't use back button)
6. Reopen app
7. Should show: 3/12 glasses ✅

### Console Check
```
✅ Water intake saved for 2026-01-06: 3/12
✅ [appears multiple times as you add glasses]
```

### Supabase Check
1. Go to https://supabase.com
2. Open your project
3. Click "Table Editor"
4. Select "water" table
5. Should see row: `{user_id: YOUR_ID, date: 2026-01-06, glasses: 3, goal: 12}`

✅ **PASS** if data persists after app restart

---

## Test 2: Steps Persistence

### Setup
```
App: Logged in
Date: Today
```

### Steps
1. Tap "Steps" card
2. Enter 5500 steps (use text field)
3. Tap "Update Steps"
4. Observe: Shows 5500/10000 ✅
5. Change goal to 8000 (use slider)
6. Observe: Shows 5500/8000 ✅
7. **Force close app**
8. Reopen app
9. Should show: 5500/8000 steps ✅

### Verification
- Console shows: `✅ Step data saved for 2026-01-06`
- Supabase shows: Step row with correct values
- Dashboard shows updated value

✅ **PASS** if data persists after restart

---

## Test 3: Mood Persistence & Multi-Date

### Setup
```
App: Logged in
Starting: With empty mood for all dates
```

### Steps
1. Tap mood icon (bottom bar)
2. Select "😊 Happy"
3. Observe: Shows "Today's mood: 😊 Happy" ✅
4. **Force close app**
5. Reopen app
6. Tap mood icon again
7. Should show: "Today's mood: 😊 Happy" ✅

### Multi-Date Test
1. In mood screen, go back to previous date using calendar/date picker (if available)
2. If no date picker: Use dashboard date selector
3. Set mood for yesterday to "😴 Tired"
4. Set mood for tomorrow to "😡 Angry"
5. Go to today - should be "😊 Happy"
6. Go to yesterday - should be "😴 Tired"
7. Go to tomorrow - should be "😡 Angry"
8. **Force close app**
9. Reopen and check all three dates
10. Each should have its own mood ✅

### Verification
- Console shows: `✅ Mood saved for 2026-01-06: 😊 Happy`
- Each date has only ONE mood (not duplicated)
- Switching dates shows correct mood

✅ **PASS** if mood saves per date without duplicates

---

## Test 4: Todo Reliability

### Setup
```
App: Logged in
Clean todos list for today
```

### Steps (Add)
1. Go to "To-Do" screen
2. Add todo "Buy groceries"
3. Press add button
4. Observe: Todo appears in list ✅
5. **Force close app**
6. Reopen app
7. Go to "To-Do"
8. Should see: "Buy groceries" ✅

### Steps (Toggle)
1. Check off the todo (checkbox)
2. Observe: Text shows strikethrough ✅
3. **Force close app**
4. Reopen app
5. Go to "To-Do"
6. Should still be: Checked (strikethrough) ✅

### Steps (Multiple)
1. Add 5 todos: "Task 1", "Task 2", "Task 3", "Task 4", "Task 5"
2. Observe: All show in list ✅
3. Check off Task 2 and Task 4
4. Delete Task 3 (tap delete icon)
5. Observe: Only Task 1, 2(checked), 4(checked), 5 remain ✅
6. **Force close app**
7. Reopen app
8. Go to "To-Do"
9. Should show same list (1, 2✓, 4✓, 5) ✅

### Console Verification
```
✅ Todo saved: abc-123 (appears for each add)
✅ Todo deleted: def-456 (appears for each delete)
```

### Supabase Check
- Todos table should have 4 rows for today
- is_completed = true/false correctly set

✅ **PASS** if todos persist, can be edited, and deleted reliably

---

## Test 5: Workout Reliability

### Setup
```
App: Logged in
Clean workouts list for today
```

### Steps (Add)
1. Go to "Workouts" screen
2. Enter:
   - Name: "Morning Run"
   - Duration: "30 min"
   - Notes: "3.5 miles"
3. Tap "Add Workout"
4. Observe: Workout appears ✅
5. **Force close app**
6. Reopen app
7. Go to "Workouts"
8. Should see: "Morning Run" with "30 min - 3.5 miles" ✅

### Steps (Edit)
1. Add another workout "Evening Yoga"
2. Tap edit icon (pencil) on Morning Run
3. Change to:
   - Name: "Morning Jog"
   - Duration: "20 min"
   - Notes: "2 miles"
4. Tap "Save"
5. Observe: Updates to "Morning Jog" ✅
6. **Force close app**
7. Reopen app
8. Should show: "Morning Jog" with changes ✅

### Steps (Delete)
1. Tap delete icon on Evening Yoga
2. Observe: Disappears ✅
3. **Force close app**
4. Reopen app
5. Should only show: Morning Jog (Evening Yoga gone) ✅

### Verification
- All 3 operations (add, edit, delete) persist
- Supabase workouts table has correct data
- No duplicate workouts

✅ **PASS** if workouts persist and CRUD works reliably

---

## Test 6: Dashboard Sync

### Setup
```
App: Logged in on dashboard
```

### Steps
1. On dashboard, note current values:
   - Water: 2/8 glasses
   - Steps: 3000/10000
   - Workouts: 1 completed

2. Tap Water card → WaterScreen opens
3. Add 2 glasses (now 4/8)
4. Change goal to 10 (now 4/10)
5. Go back to dashboard
6. Dashboard should update to: 4/10 glasses ✅

7. Tap Steps card → StepScreen opens
8. Change steps to 6000
9. Change goal to 12000
10. Go back to dashboard
11. Dashboard should update to: 6000/12000 steps ✅

12. Tap Workouts card → WorkoutScreen opens
13. Add new workout
14. Go back to dashboard
15. Workout count should increase ✅

### Verification
- Dashboard updates immediately after returning
- No stale data shown
- All values match what was entered

✅ **PASS** if dashboard syncs after each screen navigation

---

## Test 7: Error Handling

### Network Error Test
1. Enable airplane mode on device
2. Try to add water intake
3. Should see error message in SnackBar ✅
4. Check console for: `❌ Error: ...` ✅
5. Disable airplane mode
6. Try again
7. Should work normally ✅

### Permission Error Test (Requires Supabase policy modification to test)
1. If Supabase policies are wrong, error appears
2. SnackBar shows: "Error: Permission denied" ✅
3. Console shows: `❌ Error: permission denied` ✅

### Logout Test
1. Logout from app
2. Try to login
3. Logout again
4. Navigate to water screen (if accessible)
5. Should show "User not logged in" error ✅

✅ **PASS** if errors are visible and don't crash app

---

## Test 8: Date Format Verification

### Console Checking
1. Open console while running app
2. Add water intake
3. Look for console output like:
```
✅ Water intake saved for 2026-01-06: 3/8
```
4. Date format should always be: YYYY-MM-DD ✅

### Supabase Check
1. Go to water table in Supabase
2. Look at "date" column
3. Should show: "2026-01-06" (not "2026-01-06T00:00:00Z") ✅

✅ **PASS** if all dates are YYYY-MM-DD format

---

## Test 9: Multi-Day Data

### Setup
```
App: Logged in
Multiple dates with different data
```

### Steps
1. **Today (2026-01-06)**:
   - Water: 5/8 glasses
   - Steps: 8000/10000
   - Mood: Happy

2. Use dashboard date selector to go back one day

3. **Yesterday (2026-01-05)**:
   - Water: 0/8 (empty initially)
   - Steps: 0/10000 (empty)
   - Add water: 3/8
   - Add steps: 5000/10000
   - Add mood: Tired

4. Go back another day

5. **Day before (2026-01-04)**:
   - Add water: 2/8
   - Add mood: Neutral
   - Add workout: "Gym"

6. Go forward back to today (2026-01-06)

7. **Today** should still show: 5/8, 8000/10000, Happy ✅

8. Go back to yesterday (2026-01-05)

9. **Yesterday** should still show: 3/8, 5000/10000, Tired ✅

10. **Force close app and reopen**

11. All dates should retain their data ✅

### Verification
- Each date has independent data
- No crosstalk between dates
- All data persists after restart

✅ **PASS** if multi-day data persists correctly

---

## Test 10: Rapid Operations

### Quick Succession Saves
1. Add water: +1 glass
2. Add water: +1 glass
3. Add water: +1 glass
   (Don't wait for each to complete)
4. Should show: 3/8 ✅
5. **Force close immediately**
6. Reopen app
7. Should still show: 3/8 ✅

### Rapid Todo Operations
1. Add todo "Task 1"
2. Add todo "Task 2"
3. Add todo "Task 3"
4. Check off Task 1
5. Delete Task 2
6. All in rapid succession (don't wait)
7. Should have tasks: 1✓ and 3 ✅
8. **Force close**
9. Reopen
10. Should still have: 1✓ and 3 ✅

### Verification
- All operations complete (none lost)
- No duplicate entries
- No crashes or hung operations

✅ **PASS** if app handles rapid operations

---

## Complete Test Matrix

| Test | Water | Steps | Mood | Todo | Workout | Dashboard |
|------|-------|-------|------|------|---------|-----------|
| 1. Basic Persist | ✅ | ✅ | ✅ | ✅ | ✅ | - |
| 2. After Restart | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 3. Multi-Date | - | - | ✅ | ✅ | ✅ | ✅ |
| 4. Edit/Delete | - | ✅ | ✅ | ✅ | ✅ | ✅ |
| 5. Sync | - | - | - | - | - | ✅ |
| 6. Errors | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 7. Date Format | ✅ | ✅ | ✅ | ✅ | ✅ | - |
| 8. Rapid Ops | ✅ | ✅ | - | ✅ | ✅ | - |

---

## ✅ Sign-Off Criteria

Mark as **READY FOR PRODUCTION** when:

- [ ] All 10 tests pass ✅
- [ ] No console errors shown
- [ ] All ✅ log messages appear
- [ ] Supabase shows correct data
- [ ] No ❌ log messages
- [ ] No SnackBar errors (unless intentionally tested)
- [ ] Dashboard syncs correctly
- [ ] Multi-day data works
- [ ] Data persists across app kills
- [ ] Rapid operations handled well

---

## Quick Test Summary (5 Minutes)

If you just want a quick smoke test:

1. **Water**: Add glass → Close → Open → Check ✅
2. **Mood**: Select mood → Close → Open → Check ✅
3. **Todo**: Add → Check → Delete → Close → Open ✅
4. **Dashboard**: Change data → Navigate → Sync check ✅
5. **Console**: Look for ✅ messages (not ❌) ✅

If all 5 work → **Go live!** 🚀

---

**Testing Status**: Use this checklist each time before release
**Last Updated**: 2026-01-06
