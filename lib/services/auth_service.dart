// lib/services/auth_service.dart
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'user_session.dart';

// Response model for password reset
class PasswordResetResponse {
  final String verificationToken;
  final String message;

  PasswordResetResponse({
    required this.verificationToken,
    required this.message,
  });

  factory PasswordResetResponse.fromJson(Map<String, dynamic> json) {
    return PasswordResetResponse(
      verificationToken:
          json['verification_token'] ?? json['verificationToken'] ?? '',
      message: json['message'] ?? '',
    );
  }
}

// Response model for registration
class RegisterResponse {
  final String email;
  final String verificationToken;

  RegisterResponse({required this.email, required this.verificationToken});

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    // Backend returns: { "message": "...", "student_id": "...", "token": "...", "status": "success" }
    // Extract email from request or use a placeholder - backend doesn't return email in response
    return RegisterResponse(
      email: json['email'] ?? '', // Will be set from registration request
      verificationToken:
          json['token'] ??
          json['verification_token'] ??
          json['verificationToken'] ??
          '',
    );
  }
}

class AuthService with ChangeNotifier {
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String identifier, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.post(
        '/login',
        // Backend expects student_id but also accepts email in this field
        body: {'student_id': identifier, 'password': password},
        requireAuth: false,
      );

      final accessToken =
          response['access_token'] ?? response['token'] ?? response['jwt'];

      if (accessToken == null ||
          (accessToken is String && accessToken.isEmpty)) {
        _errorMessage =
            response['error'] ?? response['message'] ?? 'Login failed';
        return false;
      }

      // Save tokens
      await UserSession.setToken(accessToken.toString());

      // Persist user info for routing and profile
      await UserSession.setUserInfo(
        userId: response['student_id'] ?? response['email'] ?? '',
        role: (response['role'] ?? 'student').toString(),
        email: response['email'] ?? '',
        studentId: response['student_id'] ?? '',
        userName: [
          response['first_name'],
          response['last_name'],
        ].whereType<String>().where((e) => e.isNotEmpty).join(' ').trim(),
      );

      _isLoggedIn = true;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    try {
      // Call logout API
      // Logout is handled client-side by clearing tokens
      // No backend endpoint needed

      // Clear local session
      await UserSession.reset();

      _isLoggedIn = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Still clear local session even if API fails
      await UserSession.reset();
      _isLoggedIn = false;
      notifyListeners();
      return true;
    }
  }

  Future<bool> checkAuth() async {
    final token = await UserSession.getToken();
    _isLoggedIn = token != null && token.isNotEmpty;
    notifyListeners();
    return _isLoggedIn;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  static Future<RegisterResponse> register({
    required String studentId,
    required String email,
    required String password,
    required String username,
    required String firstName,
    required String lastName,
    required String middleName,
    required String course,
    required String yearLevel,
    required String section,
    required String department,
    required String college,
    required String contactNumber,
    required String address,
  }) async {
    try {
      // Validate required fields
      final trimmedEmail = email.trim();
      final trimmedPassword = password.trim();
      final trimmedUsername = username.trim();
      final trimmedFirstName = firstName.trim();
      final trimmedLastName = lastName.trim();
      final trimmedCourse = course.trim();
      final trimmedYearLevel = yearLevel.trim();

      if (trimmedEmail.isEmpty) throw Exception('Email is required');
      if (trimmedPassword.isEmpty) throw Exception('Password is required');
      if (trimmedUsername.isEmpty) throw Exception('Username is required');
      if (trimmedFirstName.isEmpty) throw Exception('First name is required');
      if (trimmedLastName.isEmpty) throw Exception('Last name is required');
      if (trimmedCourse.isEmpty) throw Exception('Course is required');
      if (trimmedYearLevel.isEmpty) throw Exception('Year level is required');

      final body = <String, dynamic>{
        'email': trimmedEmail,
        'password': trimmedPassword,
        'username': trimmedUsername,
        'first_name': trimmedFirstName,
        'last_name': trimmedLastName,
        'course': trimmedCourse,
        'year_level': trimmedYearLevel,
      };

      // Add optional fields only if they have values
      final trimmedMiddleName = middleName.trim();
      if (trimmedMiddleName.isNotEmpty) {
        body['middle_name'] = trimmedMiddleName;
      }

      final trimmedStudentId = studentId.trim();
      if (trimmedStudentId.isNotEmpty) {
        body['student_id'] = trimmedStudentId;
      }

      final trimmedSection = section.trim();
      if (trimmedSection.isNotEmpty) {
        body['section'] = trimmedSection;
      }

      final trimmedDepartment = department.trim();
      if (trimmedDepartment.isNotEmpty) {
        body['department'] = trimmedDepartment;
      }

      final trimmedCollege = college.trim();
      if (trimmedCollege.isNotEmpty) {
        body['college'] = trimmedCollege;
      }

      final trimmedContactNumber = contactNumber.trim();
      if (trimmedContactNumber.isNotEmpty) {
        body['contact_number'] = trimmedContactNumber;
      }

      final trimmedAddress = address.trim();
      if (trimmedAddress.isNotEmpty) {
        body['address'] = trimmedAddress;
      }

      print('📤 Registration request body: $body');

      final response = await ApiService.post(
        '/register',
        body: body,
        requireAuth: false,
      );

      print('✅ Registration response: $response');
      return RegisterResponse.fromJson(response);
    } catch (e) {
      print('❌ Registration error: $e');
      rethrow;
    }
  }

  static Future<PasswordResetResponse> requestPasswordReset({
    required String email,
  }) async {
    try {
      final response = await ApiService.post(
        '/forgot-password',
        body: {'email': email},
        requireAuth: false,
      );

      return PasswordResetResponse.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> verifyEmail({
    required String token,
    required String code,
    String? email,
  }) async {
    try {
      print('🔐 Verify Email Debug:');
      print('   Token: $token');
      print('   Code: $code');
      print('   Email: $email');

      // Send code and email in body, token in Authorization header as "Bearer <token>"
      final response = await ApiService.post(
        '/reg/verify',
        body: {'code': code, if (email != null) 'email': email},
        requireAuth: false,
        customToken: token,
      );

      print('✅ Verify Email Response: $response');
      print('   Response keys: ${response.keys.toList()}');

      // Check for success indicators
      final isSuccess =
          response['success'] == true ||
          response['status'] == 'success' ||
          response['message']?.toString().toLowerCase().contains('success') ==
              true;

      print('   Is Success: $isSuccess');
      return isSuccess;
    } catch (e) {
      print('❌ Verify Email Error: $e');
      print('   Error Type: ${e.runtimeType}');
      rethrow;
    }
  }

  static Future<String> verifyPasswordResetCode({
    required String token,
    required String code,
    required String email,
  }) async {
    try {
      final response = await ApiService.post(
        '/fgtp/verify-reset-code',
        body: {'code': code, 'token': token, 'email': email},
        requireAuth: false,
        customToken: token,
      );
      final newToken = response['token'] ?? '';
      print('📧 New reset token: $newToken');
      return newToken;
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> sendVerificationCode({
    required String email,
    required String token,
  }) async {
    try {
      print('📧 AuthService.sendVerificationCode called for $email');

      // Try sending verification code using the token
      final response = await ApiService.post(
        '/send-verification',
        body: {'email': email},
        requireAuth: false,
        customToken: token,
      );

      print('✅ Verification code sent: $response');
      return response['success'] == true ||
          response['status'] == 'success' ||
          response['message'] != null;
    } catch (e) {
      print('❌ Failed to send verification code: $e');
      rethrow;
    }
  }

  static Future<bool> resendVerificationCode({
    required String email,
    required String token,
  }) async {
    try {
      print('📧 AuthService.resendVerificationCode called for $email');

      // Try resending verification code
      final response = await ApiService.post(
        '/resend-verification',
        body: {'email': email},
        requireAuth: false,
        customToken: token,
      );

      print('✅ Verification code resent: $response');
      return response['success'] == true ||
          response['status'] == 'success' ||
          response['message'] != null;
    } catch (e) {
      print('❌ Failed to resend verification code: $e');
      rethrow;
    }
  }

  static Future<bool> resetPassword({
    required String email,
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      print('🔑 Password validation:');
      print('   Email: $email');
      print('   Token length: ${token.length}');
      print('   New Password length: ${newPassword.length}');
      print('   Confirm Password length: ${confirmPassword.length}');
      print('   Passwords match: ${newPassword == confirmPassword}');

      if (newPassword != confirmPassword) {
        throw Exception('Passwords do not match');
      }

      if (newPassword.length < 6) {
        throw Exception('Password must be at least 6 characters');
      }

      print('🔑 Resetting password for $email');

      // The token from VerifyResetCode is the JWT token that must be sent as Bearer token
      final response = await ApiService.post(
        '/reset-password',
        body: {
          'new_password': newPassword,
          'confirm_new_password': newPassword,
        },
        requireAuth: false,
        customToken: token, // Send the token as Bearer authorization
      );

      print('✅ Password reset successful: $response');
      return response['success'] == true || response['status'] == 'success';
    } catch (e) {
      print('❌ Password reset failed: $e');
      rethrow;
    }
  }
}
