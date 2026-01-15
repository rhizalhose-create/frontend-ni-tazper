import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:attendance_systems/screens/reset_password_screen.dart';
import 'package:attendance_systems/services/auth_service.dart';
import 'package:attendance_systems/services/api_service.dart';

class VerifyCodeScreen extends StatefulWidget {
  final String email;
  final String verificationToken;
  final bool isPasswordReset;

  const VerifyCodeScreen({
    super.key,
    required this.email,
    required this.verificationToken,
    this.isPasswordReset = false,
  });

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  bool _isLoading = false;
  String _code = '';
  int _resendTimer = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _setupFocusNodes();
    _startResendTimer();
    // Automatically send verification code on screen load
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _sendVerificationCode();
      }
    });
  }

  Future<void> _sendVerificationCode() async {
    try {
      print('📧 Sending verification code to ${widget.email}...');
      print('🔐 Token: ${widget.verificationToken}');

      try {
        // Use the AuthService method
        await AuthService.sendVerificationCode(
          email: widget.email,
          token: widget.verificationToken,
        );
        print('✅ Verification code sent successfully');
        _showCodeSentMessage();
        return;
      } catch (e) {
        print('⚠️ /send-verification failed: $e');

        // Try resend-verification as fallback
        try {
          await AuthService.resendVerificationCode(
            email: widget.email,
            token: widget.verificationToken,
          );
          print('✅ Verification code sent via resend endpoint');
          _showCodeSentMessage();
          return;
        } catch (e2) {
          print('⚠️ /resend-verification also failed: $e2');
        }
      }

      // If all approaches fail, show warning but allow user to proceed
      print('⚠️ Could not automatically send verification code');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              '⚠️ Could not send verification code automatically. Check your email or request a new one below.',
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      print('❌ Unexpected error sending verification code: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showCodeSentMessage() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Verification code sent to your email'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  void _setupFocusNodes() {
    for (int i = 0; i < _focusNodes.length; i++) {
      _focusNodes[i].addListener(() {
        if (!_focusNodes[i].hasFocus && i < _focusNodes.length - 1) {
          FocusScope.of(context).requestFocus(_focusNodes[i + 1]);
        }
      });
    }
  }

  void _updateCode() {
    setState(() {
      _code = _controllers.map((c) => c.text).join();
    });
  }

  Future<void> _verifyCode() async {
    if (_code.length == 6) {
      setState(() => _isLoading = true);

      try {
        String tokenToUse = widget.verificationToken;

        if (widget.isPasswordReset) {
          // For password reset, use verifyPasswordResetCode
          final newToken = await AuthService.verifyPasswordResetCode(
            token: widget.verificationToken,
            code: _code,
            email: widget.email,
          );
          // Use the new token for reset-password endpoint
          tokenToUse = newToken;
        } else {
          // For registration, use verifyEmail
          await AuthService.verifyEmail(
            token: widget.verificationToken,
            code: _code,
            email: widget.email,
          );
        }

        setState(() => _isLoading = false);

        if (widget.isPasswordReset) {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ResetPasswordScreen(
                  email: widget.email,
                  verificationToken: tokenToUse,
                ),
              ),
            );
          }
        } else {
          // Email verification successful
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                title: const Text('✓ Email Verified!'),
                content: const Text(
                  'Your email has been verified successfully. You can now log in.',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      // Pop back to login screen
                      Navigator.of(context).pop();
                    },
                    child: const Text('Go to Login'),
                  ),
                ],
              ),
            );
          }
        }
      } on ApiException catch (e) {
        setState(() => _isLoading = false);
        print('❌ Verification failed with ApiException: ${e.message}');
        _showErrorDialog(
          'Verification Failed',
          e.message.contains('Invalid')
              ? 'The verification code is incorrect or has expired.\n\nError: ${e.message}'
              : 'Verification Error: ${e.message}',
        );
      } catch (e) {
        setState(() => _isLoading = false);
        print('❌ Verification failed with Exception: $e');
        _showErrorDialog(
          'Verification Failed',
          'An unexpected error occurred: ${e.toString()}',
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the 6-digit code')),
      );
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _resendCode() async {
    if (!_canResend) return;

    setState(() {
      _isLoading = true;
      _canResend = false;
      _resendTimer = 60;
    });

    try {
      print('📧 Resending verification code to ${widget.email}...');
      print('🔐 Using verification token: ${widget.verificationToken}');

      await AuthService.resendVerificationCode(
        email: widget.email,
        token: widget.verificationToken,
      );

      print('✅ Code resent successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ New verification code sent to your email'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }

      // Start countdown timer
      _startResendTimer();
    } catch (e) {
      print('❌ Failed to resend code: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to resend code: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        setState(() {
          _canResend = true;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _startResendTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;

      setState(() {
        _resendTimer--;
        if (_resendTimer <= 0) {
          _canResend = true;
        }
      });

      return _resendTimer > 0; // Continue if timer > 0
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade600, Colors.blue.shade900],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.isPasswordReset
                                  ? 'Verify Your Identity'
                                  : 'Verify Email',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Enter 6-digit code',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Main Content Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        // Icon
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Icon(
                            Icons.mail_outline,
                            size: 50,
                            color: Colors.blue.shade600,
                          ),
                        ),
                        const SizedBox(height: 25),
                        // Title
                        const Text(
                          'Verification Code',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Subtitle
                        Text(
                          'We sent a code to\n${widget.email}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 35),
                        // 6 Digit Code Input
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            6,
                            (index) => _buildCodeInput(
                              controller: _controllers[index],
                              focusNode: _focusNodes[index],
                              index: index,
                            ),
                          ),
                        ),
                        const SizedBox(height: 35),
                        // Verify Button
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.shade600,
                                Colors.blue.shade800,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _verifyCode,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text(
                                      'Verify Code',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Resend Code Section
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Didn\'t receive the code?',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: _canResend ? _resendCode : null,
                                child: Text(
                                  _canResend
                                      ? 'Resend Code'
                                      : 'Resend in $_resendTimer sec',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: _canResend
                                        ? Colors.blue.shade600
                                        : Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCodeInput({
    required TextEditingController controller,
    required FocusNode focusNode,
    required int index,
  }) {
    return SizedBox(
      width: 48,
      height: 56,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) {
          // Move to next field if digit entered
          if (value.isNotEmpty && index < 5) {
            FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
          }
          // Move to previous field if field is empty (backspace)
          else if (value.isEmpty && index > 0) {
            FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
            // Clear the previous field
            _controllers[index - 1].clear();
          }
          _updateCode();
        },
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: Colors.blue.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blue.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blue.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 12,
          ),
        ),
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }
}
