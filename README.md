# Attendance System - Flutter Frontend

**Frontend-Backend Integration Complete** ✅

This is the Flutter frontend for the Attendance System, fully integrated with the Go Fiber backend.

---

## 🚀 Quick Start

**New to the project?** Start here: [GET_STARTED.md](GET_STARTED.md)

### 30-Second Setup
```bash
# 1. Install dependencies
flutter pub get

# 2. Start backend (in another terminal)
cd ../Attendancebackend && go run main.go

# 3. Run the app (in another terminal)
flutter run
```

---

## 📚 Documentation

| Document | Purpose |
|----------|---------|
| [**GET_STARTED.md**](GET_STARTED.md) | 👈 Start here - Step-by-step setup |
| [**START_HERE.md**](START_HERE.md) | Quick overview & architecture |
| [**INTEGRATION_GUIDE.md**](INTEGRATION_GUIDE.md) | Comprehensive integration guide |
| [**SETUP_GUIDE.md**](SETUP_GUIDE.md) | Quick reference & examples |
| [**CHECKLIST.md**](CHECKLIST.md) | Verification checklist |
| [**WHAT_WAS_DONE.md**](WHAT_WAS_DONE.md) | Complete project summary |

---

## 🏗️ Architecture

```
Flutter UI
    ↓
Services (AuthService, UserService, EventService, etc.)
    ↓
ApiService (HTTP + JWT Token Management)
    ↓
Secure Storage (flutter_secure_storage)
    ↓
Network → Go Fiber Backend (Port 3000)
    ↓
PostgreSQL Database
```

---

## ✨ What's Integrated

✅ **6 Service Files**
- API Service - HTTP client with JWT support
- Auth Service - Login, register, password reset
- User Service - Profile management
- Event Service - Event management
- Attendance Service - Attendance tracking
- User Session - Token storage & auth state

✅ **Features**
- User authentication with JWT tokens
- Secure token storage
- User profiles
- Event management
- Attendance tracking
- QR code scanning support
- Admin/superadmin roles

✅ **Documentation**
- Complete integration guide
- Code examples for every service
- Troubleshooting guide
- Platform-specific configuration

---

## 🎯 Available Services

### AuthService
```dart
await AuthService.login(identifier: 'email', password: 'pass');
await AuthService.register(...);
await AuthService.verifyEmail(email: 'email', code: '123456');
```

### UserService
```dart
await UserService.getUserProfile();
await UserService.updateProfile(...);
await UserService.changePassword(...);
```

### EventService
```dart
await EventService.getEvents();
await EventService.createEvent(...);
await EventService.getEventAttendees(eventId: 'id');
```

### AttendanceService
```dart
await AttendanceService.markAttendance(...);
await AttendanceService.scanQRCode(qrData: 'data');
```

---

## 🔧 Configuration

### Base URL
Edit `lib/services/api_service.dart`:

```dart
// Local development
static const String baseUrl = 'http://localhost:3000';

// Android emulator
// static const String baseUrl = 'http://10.0.2.2:3000';

// Physical device (replace with your IP)
// static const String baseUrl = 'http://192.168.1.100:3000';
```

### Dependencies
Already added to `pubspec.yaml`:
- `http: ^1.1.0` - HTTP client
- `flutter_secure_storage: ^9.0.0` - Secure token storage
- `provider: ^6.0.0` - State management

---

## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

See [GET_STARTED.md](GET_STARTED.md#configuration-for-different-devices) for platform-specific setup.

---

## 🧪 Testing

### Health Check
```bash
curl http://localhost:3000/health
```

### Login Test (Postman)
```
POST http://localhost:3000/login
{
  "identifier": "ADMIN001",
  "password": "password"
}
```

See [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md#testing-the-integration) for more.

---

## 📖 First Time?

1. Read [GET_STARTED.md](GET_STARTED.md) (5 minutes)
2. Run `flutter pub get` (2 minutes)
3. Start backend (1 minute)
4. Run app with `flutter run` (2 minutes)
5. Check [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md) for details

---

## 🔐 Security

✅ **JWT Authentication**
- Tokens automatically injected in requests
- Secure storage using platform encryption
- Auto-logout on 401 errors

✅ **Error Handling**
- Custom exceptions for each error type
- User-friendly error messages
- Automatic token refresh ready

---

## 🐛 Troubleshooting

### Dependency Issues
```bash
flutter clean
flutter pub get
```

### Can't Connect to Backend
1. Verify backend is running: `go run main.go`
2. Test health: `curl http://localhost:3000/health`
3. Check base URL in `api_service.dart`
4. Check firewall settings

See [GET_STARTED.md - Troubleshooting](GET_STARTED.md#troubleshooting) for more.

---

## 📞 Need Help?

- **Setup problems?** → [GET_STARTED.md](GET_STARTED.md)
- **Want examples?** → [SETUP_GUIDE.md](SETUP_GUIDE.md)
- **Full reference?** → [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md)
- **Project overview?** → [WHAT_WAS_DONE.md](WHAT_WAS_DONE.md)
- **Verify setup?** → [CHECKLIST.md](CHECKLIST.md)

---

## 📁 Project Structure

```
lib/
├── main.dart              - App initialization
├── screens/               - UI pages
└── services/              - API integration ✨ NEW
    ├── api_service.dart
    ├── auth_service.dart
    ├── user_service.dart
    ├── event_service.dart
    ├── attendance_service.dart
    └── user_session.dart
```

---

## 🚀 Deploy to Production

1. Update base URL to production domain
2. Change CORS configuration in backend
3. Enable HTTPS
4. Configure environment variables
5. Test all features

See [../Attendancebackend/BACKEND_CONFIGURATION.md](../Attendancebackend/BACKEND_CONFIGURATION.md) for backend deployment.

---

## 📝 Backend Integration

The backend is in `../Attendancebackend/` with:
- ✅ CORS enabled
- ✅ JWT authentication
- ✅ Rate limiting
- ✅ Security headers
- ✅ Complete API documentation

Frontend automatically:
- Adds JWT tokens to requests
- Handles 401 errors (logout)
- Manages token storage
- Provides error handling

---

## 🎉 Integration Status

| Component | Status |
|-----------|--------|
| Services | ✅ Complete (6 files) |
| Documentation | ✅ Complete (6 guides) |
| JWT Management | ✅ Complete |
| Error Handling | ✅ Complete |
| Dependencies | ✅ Added |
| Backend Integration | ✅ Complete |
| Testing | ✅ Ready |

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
  flutter_secure_storage: ^9.0.0
  provider: ^6.0.0
  mobile_scanner: ^5.0.0
  cupertino_icons: ^1.0.8
```

---

## 📄 License

This project is part of the Attendance System.

---

## 👨‍💻 Next Steps

1. **Run the project** → [GET_STARTED.md](GET_STARTED.md)
2. **Update screens** → [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md#integration-steps-for-screens)
3. **Deploy** → [Backend Configuration](../Attendancebackend/BACKEND_CONFIGURATION.md)

---

**Ready to get started?** → [GET_STARTED.md](GET_STARTED.md)

**Questions?** Check the [documentation index](README.md)
