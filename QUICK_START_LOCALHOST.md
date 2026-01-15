# Localhost Configuration - Quick Reference

## TL;DR - Get Running in 2 Minutes

### Step 1: Start Backend
```bash
cd your-backend-folder
npm start
# Backend should be at http://localhost:3000
```

### Step 2: Run App (Choose One)

**Windows:**
```bash
run-dev.bat chrome
```

**Mac/Linux:**
```bash
./run-dev.sh chrome
```

**Manual:**
```bash
flutter run -d chrome --dart-define=ENVIRONMENT=development
```

## ✅ What Changed

### Configuration
- **Default Environment**: `development` (was `production`)
- **Development URL**: `http://localhost:3000` (unchanged)
- **File**: `lib/config/app_config.dart`

### Email Verification (Working)
- `lib/services/auth_service.dart` - 3 new methods
  - `sendVerificationCode()`
  - `resendVerificationCode()`
  - `resetPassword()`

### Verification Screen (Simplified)
- `lib/screens/verify_code_screen.dart` - Now uses AuthService

### Password Reset (Functional)
- `lib/screens/reset_password_screen.dart` - Full API integration

## 🎯 Key Endpoints Needed

Your `http://localhost:3000` backend needs:

```
POST /register           - Create new user
POST /login              - User login
POST /forgot-password    - Start password reset
POST /send-verification  - Send verification code
POST /resend-verification - Resend code
POST /reg/verify         - Verify code
POST /reset-password     - Reset password
```

## 📱 Test the Flow

### Registration + Email Verification
1. Click "Register"
2. Fill form → Submit
3. Auto-sent to VerifyCodeScreen
4. Verification code auto-sends
5. Enter code from email
6. Success → Login

### Password Reset
1. Click "Forgot Password"
2. Enter email
3. Verification code auto-sends
4. Enter code from email
5. Enter new password
6. Success → Login

## 🔍 Debug Output

Watch for this on startup:
```
🌐 Backend URL: http://localhost:3000
📱 Environment: development
🔗 Connection: Connection successful
```

## 📂 Quick Files

- **Launcher**: `run-dev.bat` (Windows) or `run-dev.sh` (Mac/Linux)
- **Setup Guide**: `LOCALHOST_SETUP.md`
- **Config**: `lib/config/app_config.dart`
- **API Service**: `lib/services/api_service.dart`

## 🚀 Switching Environments

```bash
# Development (localhost)
flutter run -d chrome --dart-define=ENVIRONMENT=development

# Staging
flutter run -d chrome --dart-define=ENVIRONMENT=staging

# Production
flutter run -d chrome --dart-define=ENVIRONMENT=production
```

## ⚠️ Common Issues

| Issue | Solution |
|-------|----------|
| "Connection refused" | Check backend is running on port 3000 |
| "User not found" on verification | Backend endpoint needs token lookup support |
| CORS errors | Add CORS to backend |
| Code not received | Check backend email config or use console logging |

## 📋 Devices Supported

```bash
run-dev.bat chrome          # Web browser
run-dev.bat emulator-5554   # Android emulator
run-dev.bat iPhone          # iOS simulator
```

---

**Everything is configured and ready to go!** Just start your backend and run the app. 🚀
