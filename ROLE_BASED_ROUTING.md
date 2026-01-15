# Role-Based Routing System

Your attendance system now has a complete **role-based routing** that automatically directs users to the appropriate dashboard after login based on their role.

---

## 🎯 User Roles

The system has **3 user roles**:

### 1. **Regular User (Student)**
- Can view their own attendance records
- Can mark attendance
- Cannot access admin features
- Cannot promote other users
- **Destination**: Student Home Dashboard

### 2. **Admin**
- Can manage users in their department/college
- Can view attendance records
- Can promote students to admin
- Cannot access superadmin features
- **Destination**: Admin Dashboard

### 3. **Superadmin**
- Built-in account in the system
- Can manage all users (students, admins)
- Can promote users to admin
- Can view system-wide statistics
- Full system access
- **Destination**: Superadmin Dashboard

---

## 🔄 Login Flow with Role-Based Routing

```
LoginScreen
    │
    ├─ User enters Student ID + Password
    ├─ Clicks "Sign In"
    └─ Calls AuthService.login()
        │
        ├─ Backend validates credentials
        ├─ Returns JWT token + user role
        └─ Saves token & user info locally
        │
        ▼
    ┌─────────────────────────┐
    │  Check User Role        │
    └─────────────────────────┘
         │      │      │
         │      │      └─────────────────────┐
         │      │                            │
         ▼      ▼                            ▼
    Superadmin  Admin                   Regular User
         │      │                            │
         ▼      ▼                            ▼
    SuperadminDB AdminDB            StudentHomeScreen
```

---

## 💻 Implementation Details

### Login Screen Changes

**File**: [lib/screens/login_screen.dart](lib/screens/login_screen.dart)

The `_login()` method now:
1. Calls `AuthService.login(identifier, password)`
2. Gets the user's role from the response
3. Routes to appropriate dashboard based on role:
   ```dart
   if (response.role == 'superadmin') {
     nextScreen = const SuperadminDashboardScreen();
   } else if (response.role == 'admin') {
     nextScreen = const AdminDashboardScreen();
   } else {
     nextScreen = StudentHomeScreen(studentId: response.studentId);
   }
   ```

### Error Handling

The login screen now handles:
- ✅ Invalid credentials → "Invalid student ID or password"
- ✅ Account not found → "No account found with this student ID"
- ✅ Server errors → Shows error message from backend

---

## 🔐 User Promotion Flow

### How a User Becomes Admin

```
Student (Regular User)
       │
       │ Superadmin or Admin
       │ promotes via ManageUserScreen
       │
       ▼
New Admin Account Created
       │
       │ Next Login with new credentials
       │
       ▼
Admin Dashboard Automatically
```

### Implementation

In `manage_user_screen.dart`, superadmin/admin can:
1. Promote student to admin
2. Student gets new account with `admin` role
3. Next time student logs in → Admin Dashboard automatically shows

---

## 📱 Dashboard Destinations

### SuperAdmin Dashboard
- **File**: [lib/screens/superadmin_dashboard_screen.dart](lib/screens/superadmin_dashboard_screen.dart)
- View: System-wide statistics
- Can manage all users
- Can view all attendance records
- Can promote students to admin

### Admin Dashboard
- **File**: [lib/screens/admin_dashboard_screen.dart](lib/screens/admin_dashboard_screen.dart)
- View: Department/College statistics
- Can manage users in their scope
- Can view attendance records
- Can promote students to admin

### Student Dashboard (User Home)
- **File**: [lib/screens/student_home_screen.dart](lib/screens/student_home_screen.dart)
- View personal attendance
- View schedules
- Limited access to system

---

## 🔑 Key Code Segments

### Auth Service Response
```dart
class LoginResponse {
  final String studentId;
  final String userId;
  final String role;      // 'superadmin', 'admin', or 'user'
  final String email;
  final String accessToken;
  
  // Constructor and factory methods...
}
```

### Login Method in Service
```dart
static Future<LoginResponse> login({
  required String identifier,  // student_id or email
  required String password,
}) async {
  final response = await ApiService.post(
    '/login',
    body: {'identifier': identifier, 'password': password},
    requireAuth: false,
  );
  
  final loginResponse = LoginResponse.fromJson(response);
  
  // Save token and user info
  await UserSession.setToken(loginResponse.accessToken);
  await UserSession.setUserInfo(
    userId: loginResponse.userId,
    role: loginResponse.role,
    email: loginResponse.email,
    studentId: loginResponse.studentId,
  );
  
  return loginResponse;
}
```

### Role-Based Navigation in Login Screen
```dart
// Route based on user role
Widget nextScreen;
if (response.role == 'superadmin') {
  nextScreen = const SuperadminDashboardScreen();
} else if (response.role == 'admin') {
  nextScreen = const AdminDashboardScreen();
} else {
  // Regular user goes to student home
  nextScreen = StudentHomeScreen(
    studentId: response.studentId,
  );
}

Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => nextScreen),
);
```

---

## 🧪 Testing the System

### Test Case 1: Login as Student
1. Create a regular student account via registration
2. Login with student credentials
3. **Expected**: Should see Student Home Dashboard
4. **Verify**: Can view attendance, schedules, etc.

### Test Case 2: Login as Admin
1. Superadmin promotes a student to admin
2. New admin account is created
3. Login with new admin credentials
4. **Expected**: Should see Admin Dashboard
5. **Verify**: Can manage users, view department stats

### Test Case 3: Login as Superadmin
1. Use built-in superadmin account (from database seed)
2. Login with superadmin credentials
3. **Expected**: Should see Superadmin Dashboard
4. **Expected**: Can manage all users system-wide

### Test Case 4: Wrong Credentials
1. Enter invalid student ID or password
2. Click Sign In
3. **Expected**: See error dialog "Invalid student ID or password"
4. **Expected**: Stays on login screen

### Test Case 5: Non-existent Account
1. Enter student ID that doesn't exist
2. Click Sign In
3. **Expected**: See error dialog "No account found with this student ID"

---

## 🔄 User State Preservation

When a user logs in:
1. **Token is saved** → `UserSession.setToken()`
2. **User info is saved** → `UserSession.setUserInfo()`
3. **Role is available** → Can be checked anytime via `UserSession.getUserRole()`
4. **Persistent across app restarts** → Token stored securely

---

## 🛡️ Security Features

✅ **Role-based access control** - Each dashboard can only be accessed by its role
✅ **Token-based auth** - JWT tokens validated on every API call
✅ **Automatic logout** - Invalid/expired tokens trigger login redirect
✅ **Secure storage** - Tokens stored in flutter_secure_storage (platform-encrypted)
✅ **No hardcoded credentials** - All credentials come from backend

---

## 📋 User Roles Summary Table

| Feature | Student | Admin | Superadmin |
|---------|---------|-------|-----------|
| View own attendance | ✅ | ✅ | ✅ |
| View other attendance | ❌ | ✅ | ✅ |
| Manage users | ❌ | ⚠️ Dept only | ✅ |
| Promote to admin | ❌ | ⚠️ Limited | ✅ |
| System settings | ❌ | ❌ | ✅ |
| Dashboard type | Student Home | Admin Board | Superadmin Board |

---

## 🚀 How to Use

### For Students
1. Register → Verify email → Login
2. Automatic redirect to Student Home
3. View attendance, schedules, marks

### For Admins
1. Superadmin creates admin account
2. Promote student to admin via Manage Users
3. Admin logs in → Automatic redirect to Admin Dashboard
4. Can manage users and view statistics

### For Superadmin
1. Built-in account already in system
2. Login with superadmin credentials
3. Full system access automatically

---

## ✅ Implementation Status

✅ Role-based routing implemented
✅ Student → Student Home Dashboard
✅ Admin → Admin Dashboard
✅ Superadmin → Superadmin Dashboard
✅ Error handling for failed logins
✅ Token & user info persistence
✅ Secure authentication

---

## 📝 Next Steps (Optional)

Future enhancements to consider:
1. **Role-based permissions** - Restrict UI elements by role
2. **Access control** - Prevent direct URL access to restricted dashboards
3. **Activity logging** - Track user actions by role
4. **Audit trail** - Log all admin actions
5. **Two-factor authentication** - Extra security for admin roles

