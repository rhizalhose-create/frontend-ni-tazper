# Integration Configuration Reference

## Quick Setup Checklist

### Backend (.env)
- [x] APP_PORT set to 3000
- [x] DATABASE_URL configured
- [x] SMTP settings configured
- [x] CORS enabled

### Frontend Dependencies
```bash
# Install required packages
flutter pub get

# Required packages added:
# - http: ^1.1.0 (HTTP client)
# - flutter_secure_storage: ^9.0.0 (Secure token storage)
# - provider: ^6.0.0 (Optional state management)
```

### Base URL Configuration

Edit [lib/services/api_service.dart](lib/services/api_service.dart) line 6-12:

```dart
// For localhost development
static const String baseUrl = 'http://localhost:3000';

// For Android emulator
// static const String baseUrl = 'http://10.0.2.2:3000';

// For iOS simulator
// static const String baseUrl = 'http://127.0.0.1:3000';

// For physical device (replace with your server IP)
// static const String baseUrl = 'http://192.168.x.x:3000';
```

---

## Service Files Created

| Service | File | Purpose |
|---------|------|---------|
| API Service | [api_service.dart](lib/services/api_service.dart) | Core HTTP client with JWT support |
| Auth Service | [auth_service.dart](lib/services/auth_service.dart) | Login, register, password reset |
| User Service | [user_service.dart](lib/services/user_service.dart) | User profile management |
| Event Service | [event_service.dart](lib/services/event_service.dart) | Event CRUD operations |
| Attendance Service | [attendance_service.dart](lib/services/attendance_service.dart) | Attendance tracking |
| User Session | [user_session.dart](lib/services/user_session.dart) | Authentication state management |

---

## How to Use Services in Screens

### Example 1: Login Screen
```dart
import 'package:attendance_systems/services/auth_service.dart';
import 'package:attendance_systems/services/user_session.dart';

Future<void> _login() async {
  try {
    final response = await AuthService.login(
      identifier: emailOrStudentId,
      password: password,
    );
    
    // Navigate based on role
    if (response.role == 'superadmin') {
      Navigator.of(context).pushReplacementNamed('/superadmin-dashboard');
    } else if (response.role == 'admin') {
      Navigator.of(context).pushReplacementNamed('/admin-dashboard');
    } else {
      Navigator.of(context).pushReplacementNamed('/student-home');
    }
  } on UnauthorizedException {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invalid credentials')),
    );
  } on ApiException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: ${e.message}')),
    );
  }
}
```

### Example 2: Get User Profile
```dart
import 'package:attendance_systems/services/user_service.dart';

@override
void initState() {
  super.initState();
  _loadProfile();
}

Future<void> _loadProfile() async {
  try {
    final profile = await UserService.getUserProfile();
    setState(() {
      userName = profile.firstName;
      userEmail = profile.email;
    });
  } on UnauthorizedException {
    // Navigate to login
    Navigator.of(context).pushReplacementNamed('/login');
  }
}
```

### Example 3: Get Events
```dart
import 'package:attendance_systems/services/event_service.dart';

Future<void> _loadEvents() async {
  try {
    final response = await EventService.getEvents(
      status: 'upcoming',
      page: 1,
    );
    setState(() {
      events = response.events;
    });
  } on ApiException catch (e) {
    print('Error loading events: ${e.message}');
  }
}
```

### Example 4: Mark Attendance
```dart
import 'package:attendance_systems/services/attendance_service.dart';

Future<void> _markAttendance(String eventId) async {
  try {
    final response = await AttendanceService.markAttendance(
      eventId: eventId,
      userId: await UserSession.getUserId() ?? '',
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response.message)),
    );
  } on ApiException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: ${e.message}')),
    );
  }
}
```

### Example 5: Logout
```dart
import 'package:attendance_systems/services/auth_service.dart';

Future<void> _logout() async {
  await AuthService.logout();
  Navigator.of(context).pushReplacementNamed('/login');
}
```

---

## API Endpoint Reference

### Authentication
```
POST   /login               - Login
POST   /register            - Register new account
POST   /verify              - Verify email
POST   /forgot-password     - Request password reset
POST   /verify-reset        - Verify reset code
POST   /reset-password      - Reset password
```

### Users
```
GET    /users/me            - Get current user
GET    /users               - Get all users (admin)
GET    /users/:id           - Get user by ID
PUT    /users/me            - Update profile
POST   /change-password     - Change password
POST   /users/me/delete     - Delete account
POST   /promote             - Promote user (admin)
```

### Events
```
GET    /events              - List events
POST   /events              - Create event
GET    /events/:id          - Get event details
PUT    /events/:id          - Update event
DELETE /events/:id          - Delete event
GET    /events/:id/attendees - Get attendees
GET    /events/:id/qr-code  - Get QR code
GET    /events/:id/stats    - Get statistics
```

### Attendance
```
GET    /attendance          - Get records
POST   /attendance          - Mark attendance
POST   /attendance/qr-scan  - Scan QR code
GET    /attendance/stats    - Get statistics
```

---

## Error Handling

All API services throw custom exceptions:

```dart
try {
  // API call
} on BadRequestException catch (e) {
  // 400 - Bad request
} on UnauthorizedException catch (e) {
  // 401 - Token invalid/expired
} on ForbiddenException catch (e) {
  // 403 - No permission
} on NotFoundException catch (e) {
  // 404 - Not found
} on ConflictException catch (e) {
  // 409 - Conflict
} on ValidationException catch (e) {
  // 422 - Validation error
} on RateLimitException catch (e) {
  // 429 - Too many requests
} on ServerException catch (e) {
  // 500+ - Server error
} on TimeoutException catch (e) {
  // Timeout
} on ApiException catch (e) {
  // Generic error
}
```

---

## Testing with Postman

1. Set up environment variables in Postman:
   - `base_url`: http://localhost:3000
   - `token`: (will be set after login)

2. Test Login endpoint:
   ```
   POST {{base_url}}/login
   Body (JSON):
   {
     "identifier": "student_id_or_email",
     "password": "password"
   }
   ```

3. Copy token from response and set in Postman variable

4. Use token in other requests:
   ```
   Authorization: Bearer {{token}}
   ```

---

## Platform-Specific Configuration

### Android Emulator
- Change base URL to: `http://10.0.2.2:3000`
- Ensure backend is accessible from emulator
- May need to add security cleartext traffic exception

### iOS Simulator
- Change base URL to: `http://127.0.0.1:3000`
- Use `localhost` for simulator running on same machine

### Physical Device
- Change base URL to: `http://<YOUR_DEVICE_IP>:3000`
- Ensure device is on same network as backend
- Firewall may need to be configured

---

## Debugging

Enable debugging logs in api_service.dart:
```dart
// Add to _handleResponse method
debugPrint('API Response: ${response.statusCode} ${response.body}');
```

Check user session:
```dart
final token = await UserSession.getToken();
final userId = await UserSession.getUserId();
final role = UserSession.getUserRole();
print('Token: $token, UserId: $userId, Role: $role');
```

---

## Next Steps

1. Update all screen files to use new services
2. Implement proper loading states with widgets
3. Add form validation
4. Configure navigation based on user roles
5. Set up proper error handling and user feedback
6. Test with real backend
7. Configure for production (HTTPS, domain, etc.)

