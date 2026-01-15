# 🧪 Setup & Testing Guide - User Scanning Screen

## ✅ Prerequisites

Before testing, ensure:

- [ ] Backend (Go Fiber) is running
- [ ] Backend is accessible at configured URL (e.g., http://localhost:8080)
- [ ] Database has user records
- [ ] You have admin/superadmin account for testing

---

## 🔧 Setup Steps

### Step 1: Verify Backend is Running

```bash
# Terminal 1: Go to backend folder
cd Attendancebackend

# Run backend
go run main.go

# Should see output like:
# ⇨ http server started on [::]:8080
```

### Step 2: Configure Backend URL (if needed)

In `lib/services/api_service.dart`:
```dart
const String baseUrl = 'http://your-backend-url:8080';
```

### Step 3: Ensure Flutter Dependencies

```bash
cd frontend-ni-tazper

# Get dependencies
flutter pub get

# Should complete without errors
```

### Step 4: Run Flutter App

```bash
# Option 1: Run on Android
flutter run

# Option 2: Run on iOS
flutter run -d iPhone

# Option 3: Run on Web
flutter run -d chrome
```

---

## 🧪 Testing Procedure

### Test 1: Initial Load

**What to do:**
1. Start the app
2. Login with admin credentials
3. Navigate to "Users" tab (3rd button in bottom nav)

**Expected Result:**
- Loading spinner appears briefly
- User list loads with real users from database
- No error messages
- Users display correctly

**If it fails:**
```
Possible causes:
❌ Backend not running → Start backend
❌ Wrong URL → Check api_service.dart baseUrl
❌ Token not saving → Check UserSession
❌ API endpoint missing → Check backend /users route
```

---

### Test 2: Role Filtering

**What to do:**
1. Wait for users to load
2. Click "Student" button
3. Verify only students show
4. Click "Admin" button
5. Verify only admins show
6. Click "All" to reset

**Expected Result:**
- List updates instantly when clicking filters
- Only users with matching role appear
- Case-insensitive matching works
- All filter shows complete list

**If it fails:**
```
Possible causes:
❌ Role names mismatch → Check user.role values
❌ Filter logic broken → Check filteredUsers getter
```

---

### Test 3: View User Details

**What to do:**
1. Click "Edit" button on any user
2. Read the displayed information
3. Click "Close" button

**Expected Result:**
- Dialog appears with user information
- Shows: Email, Student ID, Course, Department
- Information is correct/matches the card
- Can close dialog properly

**If it fails:**
```
Possible causes:
❌ Dialog won't show → Check _showEditUserDialog method
❌ Wrong data shown → Check user object properties
```

---

### Test 4: User Promotion (Superadmin Only)

**Prerequisite:** Login as superadmin

**What to do:**
1. Click "Promote" button on a non-superadmin user
2. Select "Admin" from dialog
3. Observe success message
4. Verify user role changed in list

**Expected Result:**
- Promote button only appears for non-superadmin users
- Dialog shows current role and options
- Clicking role sends API request
- Success message appears
- User list refreshes with updated role
- Role badge on card updates

**If it fails:**
```
Possible causes:
❌ Promote button missing → Check isSuperadmin() status
❌ Dialog won't open → Check _showPromoteDialog method
❌ API error → Check /promote endpoint in backend
❌ List doesn't refresh → Check _loadUsers() in callback
```

---

### Test 5: Error Handling

**What to do:**
1. Stop the backend server (Ctrl+C)
2. Restart the app or pull to refresh
3. Watch for error screen
4. Click "Retry" button

**Expected Result:**
- Error message displays
- Retry button appears
- Clicking retry attempts to reconnect
- Once backend restarts, retry should work

**If it fails:**
```
Possible causes:
❌ No error shown → Check error handling in _loadUsers()
❌ App crashes → Check try-catch blocks
```

---

### Test 6: Empty Result Handling

**What to do:**
1. Filter to a role with no users (e.g., if no teachers)
2. Observe empty state

**Expected Result:**
- Shows "No users found" message
- List doesn't crash
- Can switch to other filters

**If it fails:**
```
Possible causes:
❌ App crashes → Check empty list handling
```

---

## 🐛 Debugging Tips

### Enable Debug Logging

In `main.dart`:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Add debug logging
  debugPrint('Starting app initialization...');
  
  await UserSession.initialize();
  final isBackendHealthy = await ApiService.healthCheck();
  
  debugPrint('Backend Health: $isBackendHealthy');

  runApp(const MyApp());
}
```

### Check API Calls

Open Flutter DevTools:
```bash
flutter pub global activate devtools
devtools
```

Monitor network requests to see:
- API request URLs
- Headers (including JWT token)
- Response status codes
- Response body

### Check Console Output

Watch for errors in terminal:
```bash
I/flutter (12345): HTTP Request: GET /users
I/flutter (12345): Response: 200 OK
I/flutter (12345): Users loaded: 42 users
```

### Common Debug Messages

```dart
// Add in code to debug
debugPrint('Users loaded: ${allUsers.length}');
debugPrint('Filtered users: ${filteredUsers.length}');
debugPrint('Selected role: $_selectedRole');
```

---

## 🔍 Verification Checklist

### UI Elements Present
- [ ] Top navbar with title "Manage Users"
- [ ] Filter buttons (All, Student, Admin, Superadmin, Teacher)
- [ ] User cards with name, email, ID, role, department
- [ ] Edit and Promote buttons
- [ ] Bottom navigation bar
- [ ] Loading spinner when fetching
- [ ] Error screen with retry option
- [ ] Empty state message

### Functionality Working
- [ ] Users load from API on screen open
- [ ] Filtering by role works
- [ ] Edit button opens dialog
- [ ] Edit dialog shows user info
- [ ] Promote button appears (superadmin only)
- [ ] Promote button opens dialog
- [ ] Dialog allows selecting new role
- [ ] API call promotes user
- [ ] Success message shows
- [ ] List refreshes after promote
- [ ] Error handling works
- [ ] Retry button works

### Data Display
- [ ] User name correct (First + Last)
- [ ] Email correct
- [ ] Student ID correct
- [ ] Role correct
- [ ] Course correct
- [ ] Department correct
- [ ] Email verification status correct

### Error Scenarios
- [ ] Handles missing backend gracefully
- [ ] Shows error message with details
- [ ] Retry button functional
- [ ] No crashes on network error
- [ ] Empty user list handled

---

## 📝 Test Results Template

### Test Run 1: [Date/Time]
```
Tester: _______________
Device: _______________
Backend: Running [ ] Not Running [ ]

Test Results:
- Load users: ✓ ✗
- Filtering: ✓ ✗
- View details: ✓ ✗
- Promote user: ✓ ✗ (N/A - not superadmin)
- Error handling: ✓ ✗

Issues found:
1. ________________
2. ________________

Notes:
_____________________
```

---

## 🚀 Performance Testing

### Load Testing
```
Metric: Time to load users
Target: < 2 seconds for 50 users

Test:
1. Open Users screen
2. Note time until list appears
3. Measure with stopwatch

Expected: ~1-2 seconds
```

### Responsiveness Testing
```
Metric: Filter button response time
Target: Instant (< 100ms)

Test:
1. Click different role filters rapidly
2. List should update instantly
3. No lag or stutter

Expected: Smooth, instant updates
```

### Memory Testing
```
Monitor in DevTools:
- Memory usage when opening screen
- Memory usage while scrolling
- Memory after closing/reopening

Expected: Stable, no memory leaks
```

---

## 🔐 Security Testing

### JWT Token Verification
```
Check that:
- Token is included in every request
- Token is sent in Authorization header
- Invalid token returns 401 error
- Expired token shows login screen
```

### Permission Testing
```
Check that:
- Regular student can't see promote button
- Admin can see users but not promote
- Superadmin can see all features
- Unauthorized users can't promote
```

---

## 📊 Final Verification

Before considering complete:

- [ ] All test cases pass
- [ ] No console errors
- [ ] No null exceptions
- [ ] Handles all error scenarios
- [ ] UI is responsive and smooth
- [ ] Data is accurate and up-to-date
- [ ] Permissions work correctly
- [ ] Performance is acceptable

---

## 🎉 Success Criteria

Screen is production-ready when:

✅ Users load from real API  
✅ No "Unexpected null value" errors  
✅ Filtering works correctly  
✅ User actions (edit, promote) work  
✅ Error handling is complete  
✅ UI is responsive and smooth  
✅ All test cases pass  
✅ Team approves for production  

---

## 📞 Troubleshooting Guide

| Problem | Cause | Solution |
|---------|-------|----------|
| "Unexpected null value" error | Old code | Restart app, clear cache |
| Loading spinner never stops | Backend not running | Start backend server |
| Empty user list | No users in DB | Add test users in backend |
| Promote doesn't work | User not superadmin | Test with superadmin account |
| "Connection refused" | Wrong backend URL | Check baseUrl in api_service.dart |
| No error message on failure | Error not caught | Check try-catch blocks |
| Promote button missing | Logic condition wrong | Check condition in build |

---

## 📚 Related Documentation

- [Backend Documentation](../Attendancebackend/API_DOCUMENTATION.md)
- [API Integration Guide](./INTEGRATION_GUIDE.md)
- [Code Changes Summary](./CODE_CHANGES_SUMMARY.md)
- [Before/After Comparison](./BEFORE_AFTER_COMPARISON.md)

---

## ✨ Completion Status

Once all tests pass and checklist items are verified, the User Scanning Screen is **✅ PRODUCTION READY**!

**Status: READY FOR TESTING** 🚀
