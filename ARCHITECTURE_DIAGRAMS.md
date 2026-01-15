# Localhost Architecture & Flow Diagrams

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    FLUTTER APP (Localhost)                  │
│                                                               │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              AppConfig (lib/config/)                │    │
│  │  ┌─────────────────────────────────────────────────┐│    │
│  │  │ Environment: development (default)             ││    │
│  │  │ Backend URL: http://localhost:3000            ││    │
│  │  │ Can override: production/staging               ││    │
│  │  └─────────────────────────────────────────────────┘│    │
│  └─────────────────────────────────────────────────────┘    │
│                          │                                    │
│                          ↓                                    │
│  ┌─────────────────────────────────────────────────────┐    │
│  │         AuthService (lib/services/auth/)           │    │
│  │  ┌─────────────────────────────────────────────────┐│    │
│  │  │ - login()                                       ││    │
│  │  │ - register()                                    ││    │
│  │  │ - sendVerificationCode()     ✅ NEW            ││    │
│  │  │ - resendVerificationCode()   ✅ NEW            ││    │
│  │  │ - verifyEmail()                                ││    │
│  │  │ - resetPassword()            ✅ NEW            ││    │
│  │  │ - requestPasswordReset()                       ││    │
│  │  └─────────────────────────────────────────────────┘│    │
│  └─────────────────────────────────────────────────────┘    │
│                          │                                    │
│                          ↓                                    │
│  ┌─────────────────────────────────────────────────────┐    │
│  │         ApiService (lib/services/api/)             │    │
│  │  ┌─────────────────────────────────────────────────┐│    │
│  │  │ - post(endpoint, body, headers, token)         ││    │
│  │  │ - get(endpoint, headers, token)                ││    │
│  │  │ - put(endpoint, body, headers, token)          ││    │
│  │  │ - Custom token support for verification       ││    │
│  │  │ - Error handling & response parsing            ││    │
│  │  └─────────────────────────────────────────────────┘│    │
│  └─────────────────────────────────────────────────────┘    │
│                          │                                    │
└──────────────────────────┼────────────────────────────────────┘
                           │
                           │ HTTP Requests
                           │ (JSON)
                           │
┌──────────────────────────↓────────────────────────────────────┐
│              Node.js/Express Backend                          │
│              (http://localhost:3000)                          │
│                                                                │
│  ┌──────────────────────────────────────────────────────┐    │
│  │           Authentication Routes                      │    │
│  │  POST /register          → Create user + token      │    │
│  │  POST /login             → Authenticate + token     │    │
│  │  POST /forgot-password   → Send reset code          │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                                │
│  ┌──────────────────────────────────────────────────────┐    │
│  │         Email Verification Routes (NEW)             │    │
│  │  POST /send-verification     → Send code (auth)     │    │
│  │  POST /resend-verification   → Resend (auth)        │    │
│  │  POST /reg/verify            → Verify code (auth)   │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                                │
│  ┌──────────────────────────────────────────────────────┐    │
│  │         Password Reset Routes (NEW)                 │    │
│  │  POST /reset-password        → Update password      │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                                │
│  ┌──────────────────────────────────────────────────────┐    │
│  │         Database / Email Service                     │    │
│  │  - User table                                        │    │
│  │  - Verification tokens                              │    │
│  │  - Email sending (Mailtrap/Ethereal/SendGrid)      │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                                │
└────────────────────────────────────────────────────────────────┘
```

---

## 📱 Registration Flow Diagram

```
┌──────────────────┐
│ Registration     │
│ Screen           │
└────────┬─────────┘
         │ User fills form & clicks "Register"
         ↓
┌──────────────────────────────────────┐
│ AuthService.register()               │
│ ├─ POST /register                    │
│ ├─ Backend: Create user              │
│ └─ Returns: verification token       │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ VerifyCodeScreen loads               │
│ ├─ _sendVerificationCode() auto-runs │
│ └─ (delayed 500ms)                   │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ AuthService.sendVerificationCode()   │
│ ├─ POST /send-verification           │
│ │  Header: Authorization: Bearer {token}
│ └─ Backend: Send code to email       │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ User receives email with code        │
│ Enters 6-digit code                  │
│ Clicks "Verify Code"                 │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ AuthService.verifyEmail()            │
│ ├─ POST /reg/verify                  │
│ │  Header: Authorization: Bearer {token}
│ └─ Body: { code: "123456" }          │
└────────┬─────────────────────────────┘
         │
         ├─ Success? ──→ Show dialog "Email Verified!"
         │               Pop to Login Screen
         │
         └─ Error? ──→ Show error message
                      Allow retry
```

---

## 🔑 Password Reset Flow Diagram

```
┌──────────────────┐
│ Login Screen     │
│ "Forgot          │
│ Password?"       │
└────────┬─────────┘
         │ Click "Forgot Password"
         ↓
┌──────────────────────────────────────┐
│ ForgotPasswordScreen                 │
│ ├─ User enters email                 │
│ └─ Clicks "Send Reset Code"          │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ AuthService.requestPasswordReset()   │
│ ├─ POST /forgot-password             │
│ │  Body: { email: "..." }            │
│ └─ Returns: verification token       │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ VerifyCodeScreen loads               │
│ (isPasswordReset: true)              │
│ ├─ _sendVerificationCode() auto-runs │
│ └─ (delayed 500ms)                   │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ AuthService.sendVerificationCode()   │
│ ├─ POST /send-verification           │
│ │  Header: Authorization: Bearer {token}
│ └─ Backend: Send code to email       │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ User receives email with code        │
│ Enters 6-digit code                  │
│ Clicks "Verify Code"                 │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ AuthService.verifyEmail()            │
│ ├─ POST /reg/verify                  │
│ │  Header: Authorization: Bearer {token}
│ └─ Body: { code: "123456" }          │
└────────┬─────────────────────────────┘
         │ Success
         ↓
┌──────────────────────────────────────┐
│ ResetPasswordScreen loads            │
│ ├─ Receives email & verificationToken│
│ ├─ User enters new password          │
│ └─ Clicks "Reset Password"           │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ AuthService.resetPassword()          │
│ ├─ POST /reset-password              │
│ │  Header: Authorization: Bearer {token}
│ │  Body: {                           │
│ │    email: "...",                   │
│ │    password: "newPassword"         │
│ │  }                                 │
│ └─ Backend: Update password          │
└────────┬─────────────────────────────┘
         │
         ├─ Success ──→ Show dialog "Password reset successful!"
         │              Pop to Login Screen
         │
         └─ Error ──→ Show error message
                      Allow retry
```

---

## 🔄 Error Handling Flow

```
┌─────────────────────────────────────┐
│ API Request                         │
│ AuthService → ApiService.post()     │
└────────┬────────────────────────────┘
         │
         ↓
    ┌────────────────┐
    │ Response OK?   │
    └────┬───────┬───┘
         │Yes    │No
         │       └──→ ┌──────────────────────┐
         │           │ Exception thrown:    │
         │           │ ApiException         │
         │           │ NetworkException     │
         │           │ TimeoutException     │
         │           └──────┬───────────────┘
         │                  │
         │                  ↓
    ┌────┴─────────────────────────────┐
    │ Catch Block in Calling Function  │
    │ (VerifyCodeScreen, etc.)         │
    │                                  │
    │ Print error to console:          │
    │ ❌ Error message                 │
    │                                  │
    │ Show to user:                    │
    │ SnackBar or Dialog               │
    │ Allow retry or manual action     │
    └────────────────────────────────────┘
         │                                  
         ↓                                  
    ┌────────────────┐
    │ Success or     │
    │ Retry?         │
    └────┬───────────┘
         │
         └─→ Success: Continue flow
             Failure: Show error, allow retry
```

---

## 🔐 Token Flow Diagram

```
User Registration
     │
     ↓
Backend /register endpoint
     │
     ├─ Validate credentials
     ├─ Create user in database
     └─ Generate verification token
          │
          ↓
     Return to app:
     {
       "token": "eyJhbGciOi...",
       "message": "success",
       "student_id": "STU001"
     }
          │
          ↓
Frontend: Store token
     │
     ├─ Pass to VerifyCodeScreen
     │
     ├─ Use in Authorization header:
     │  Authorization: Bearer eyJhbGciOi...
     │
     ├─ Call /send-verification
     │  (Backend looks up user by token)
     │
     ├─ Call /reg/verify
     │  (Backend verifies code with token)
     │
     └─ On password reset:
        Use same token in /reset-password
```

---

## 📊 Environment Selection Flow

```
┌────────────────────────────────────────┐
│ App Startup (main.dart)               │
└────────┬─────────────────────────────┘
         │
         ↓
┌────────────────────────────────────────┐
│ _initializeApp()                       │
│ └─ ApiService.setBaseUrl()            │
│    └─ Uses AppConfig.backendUrl       │
└────────┬─────────────────────────────┘
         │
         ↓
┌────────────────────────────────────────┐
│ AppConfig.backendUrl getter           │
│ Switch(environment)                    │
└────┬───────────┬──────────┬───────────┘
     │           │          │
case 'dev' case 'staging' case 'prod'
     │           │          │
     ↓           ↓          ↓
http://localhost    https://staging    https://prod
     3000        .onrender.com    .onrender.com
     │           │          │
     └───────────┴──────────┘
           │
           ↓
    All API calls use
    selected URL
```

---

## 🎯 Configuration Matrix

```
┌─────────────────────────────────────────────────────────────┐
│                  ENVIRONMENT SELECTION                       │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  $ flutter run -d chrome                                   │
│  (No --dart-define)                                        │
│  │                                                          │
│  └─→ ENVIRONMENT = 'development' (DEFAULT)                 │
│      └─→ backendUrl = http://localhost:3000               │
│                                                              │
│  ---────────────────────────────────────────────────────    │
│                                                              │
│  $ flutter run -d chrome                                   │
│    --dart-define=ENVIRONMENT=staging                       │
│  │                                                          │
│  └─→ ENVIRONMENT = 'staging'                               │
│      └─→ backendUrl = https://newset-staging.onrender.com │
│                                                              │
│  ---────────────────────────────────────────────────────    │
│                                                              │
│  $ flutter run -d chrome                                   │
│    --dart-define=ENVIRONMENT=production                    │
│  │                                                          │
│  └─→ ENVIRONMENT = 'production'                            │
│      └─→ backendUrl = https://newset.onrender.com         │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## ✅ Verification Checklist Flow

```
┌──────────────────────────┐
│ Start Backend            │
│ npm start                │
└────────┬─────────────────┘
         │ Listening on :3000?
         ↓
┌──────────────────────────────────────┐
│ ✅ Backend Running                   │
│    http://localhost:3000 accessible │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ Run Flutter App                      │
│ run-dev.bat chrome                   │
│ (or manual command)                  │
└────────┬─────────────────────────────┘
         │
         ↓
┌──────────────────────────────────────┐
│ App Starts                           │
│ Check initialization log:            │
│ 🌐 Backend URL: http://localhost:3000│
│ 📱 Environment: development          │
│ 🔗 Connection: Connection successful │
└────────┬─────────────────────────────┘
         │ All good?
         ↓
┌──────────────────────────────────────┐
│ ✅ Ready for Testing!                │
│ Test Registration & Email Verify     │
│ Test Password Reset                  │
└──────────────────────────────────────┘
```

---

**These diagrams show the complete architecture and flow of the localhost setup.** All systems work together to provide full email verification and password reset functionality on your local machine.
