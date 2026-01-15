# Running the App on Localhost

## Quick Start

### 1. **Start Your Backend Server**
Make sure your Node.js/Express backend is running on localhost:3000:
```bash
cd your-backend-directory
npm install
npm start
```

Backend should be accessible at: `http://localhost:3000`

### 2. **Run the Flutter App**

#### **For Web Development:**
```bash
flutter run -d chrome --dart-define=ENVIRONMENT=development
```

#### **For Android Emulator:**
```bash
flutter run -d emulator-5554 --dart-define=ENVIRONMENT=development
```

#### **For iOS Simulator:**
```bash
flutter run -d iPhone --dart-define=ENVIRONMENT=development
```

### 3. **Verify Connection**
When the app starts, you should see in the console:
```
App Initialization:
🌐 Backend URL: http://localhost:3000
📱 Environment: development
🔗 Connection: Connection successful
```

## Configuration Details

### Environment Variables
The app uses the `ENVIRONMENT` variable to determine which backend URL to use:

```dart
// Default: development
// Available values: 'development', 'staging', 'production'
```

### AppConfig Settings (`lib/config/app_config.dart`)

```dart
static const String environment = String.fromEnvironment(
  'ENVIRONMENT',
  defaultValue: 'development',  // ✅ Now defaults to development
);

// Backend URLs
static const String developmentBackend = 'http://localhost:3000';  // ✅ Localhost
static const String stagingBackend = 'https://newset-staging.onrender.com';
static const String productionBackend = 'https://newset.onrender.com';
```

### URL Mapping
- **Development** → `http://localhost:3000`
- **Staging** → `https://newset-staging.onrender.com`
- **Production** → `https://newset.onrender.com`

## API Endpoints Required (Localhost)

Your backend at `http://localhost:3000` must have these endpoints:

### Authentication
- `POST /register` - User registration
- `POST /login` - User login
- `POST /forgot-password` - Request password reset

### Email Verification (NEW)
- `POST /send-verification` - Send verification code
- `POST /resend-verification` - Resend verification code
- `POST /reg/verify` - Verify code and confirm email

### Password Reset (NEW)
- `POST /reset-password` - Reset password after verification

## Testing Email Verification Flow

### 1. Registration → Email Verification
```
1. Open app → Register Screen
2. Fill registration form with test data
3. Click "Register"
4. Auto-redirected to VerifyCodeScreen
5. Verification code should auto-send
6. Check your email (or backend logs) for the code
7. Enter 6-digit code
8. Success → Login Screen
```

### 2. Password Reset Flow
```
1. Login Screen → "Forgot Password"
2. Enter registered email
3. Auto-redirected to VerifyCodeScreen
4. Verification code should auto-send
5. Enter 6-digit code
6. Reset password screen opens
7. Enter new password (min 6 characters)
8. Success → Login with new password
```

## Console Logging

All operations log to console with emoji indicators:

```
📧 Email/verification operations
✅ Success messages
❌ Error messages
⚠️ Warning messages
🔐 Security-related operations
🔑 Password operations
🌐 Network operations
```

Example output:
```
📧 Sending verification code to user@example.com...
🔐 Token: eyJhbGciOiJIUzI1NiIs...
✅ Verification code sent successfully
```

## Debugging Tips

### 1. Check Backend Connection
The app will display connection status on startup:
```
🔗 Connection: Connection successful
```

### 2. Enable Detailed Logging
All API calls are logged. Check the console for:
- Request details (endpoint, method, body)
- Response details
- Error messages

### 3. Check Email (if backend sends emails)
For development, you can:
- Use a test email service (Mailtrap, Ethereal, etc.)
- Log codes to backend console instead
- Mock email sending in backend

### 4. Network Issues
If you see "Connection failed":
- Ensure backend is running on port 3000
- Check firewall settings
- Try: `curl http://localhost:3000/health`

## Switching Between Environments

### To Production
```bash
flutter run -d chrome --dart-define=ENVIRONMENT=production
```

### To Staging
```bash
flutter run -d chrome --dart-define=ENVIRONMENT=staging
```

### To Development (Default)
```bash
flutter run -d chrome --dart-define=ENVIRONMENT=development
```

## Common Issues & Solutions

### Issue: "Connection refused" or "Unable to connect to localhost:3000"
**Solution:**
- Verify backend is running: `curl http://localhost:3000`
- Check backend is listening on port 3000
- Check firewall isn't blocking localhost:3000

### Issue: "User not found" on verification
**Solution:**
- Ensure `/send-verification` endpoint looks up user by token
- Check token is properly passed in Authorization header
- Verify backend creates user before sending verification code

### Issue: CORS errors
**Solution:**
- Backend needs to allow requests from `http://localhost:3000` (for app requests)
- Add to backend: `app.use(cors())`

### Issue: Verification code not received
**Solution:**
- Check backend email configuration
- Check backend logs for email sending errors
- Use test email service (Ethereal, Mailtrap)
- Backend can log code to console instead of emailing

## Files Modified for Localhost Support

1. **`lib/config/app_config.dart`**
   - Changed default environment from 'production' to 'development'
   - Uses `http://localhost:3000` for development

2. **`lib/services/api_service.dart`**
   - Already has localhost configuration
   - Uses AppConfig for URL selection

3. **`lib/services/auth_service.dart`**
   - New verification methods
   - `sendVerificationCode()`
   - `resendVerificationCode()`
   - `resetPassword()`

4. **`lib/screens/verify_code_screen.dart`**
   - Simplified endpoint calls
   - Uses AuthService methods

5. **`lib/screens/reset_password_screen.dart`**
   - Fully functional password reset
   - Calls `AuthService.resetPassword()`

## Backend Integration Checklist

- [ ] Backend running on `http://localhost:3000`
- [ ] `POST /register` endpoint implemented
- [ ] `POST /login` endpoint implemented
- [ ] `POST /forgot-password` endpoint implemented
- [ ] `POST /send-verification` endpoint implemented
- [ ] `POST /resend-verification` endpoint implemented
- [ ] `POST /reg/verify` endpoint implemented
- [ ] `POST /reset-password` endpoint implemented
- [ ] All endpoints accept JSON body
- [ ] Authorization header support (Bearer token)
- [ ] CORS configured if needed
- [ ] Test data available for testing

## Next Steps

1. Start your backend on localhost:3000
2. Run the Flutter app with `--dart-define=ENVIRONMENT=development`
3. Test registration flow → email verification
4. Test password reset flow
5. Check console logs for any errors
6. Deploy to staging/production when ready

## Production Deployment

When ready to deploy:

1. Change environment to production
2. Backend must be at `https://newset.onrender.com`
3. Run: `flutter run --dart-define=ENVIRONMENT=production`
4. All API calls will use production URLs
