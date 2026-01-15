import 'package:flutter/material.dart';
import 'package:attendance_systems/services/auth_service.dart';
import 'package:attendance_systems/services/api_service.dart';
import 'verify_code_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _courseController = TextEditingController();
  final _yearLevelController = TextEditingController();
  final _sectionController = TextEditingController();
  final _departmentController = TextEditingController();
  final _collegeController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _addressController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;

  // Dropdown options
  final List<String> courseOptions = [
    'Bachelor of Science in Information Technology',
    'Bachelor of Science in Computer Science',
    'Bachelor of Science in Mathematics',
    'Bachelor of Science in Physics',
    'Bachelor of Science in Chemistry',
    'Bachelor of Science in Biology',
    'Bachelor of Science in Psychology',
    'Bachelor of Science in Sociology',
    'Bachelor of Science in Economics',
    'Bachelor of Science in Political Science',
    'Bachelor of Science in English',
    'Bachelor of Science in History',
    'Bachelor of Science in Philosophy',
    'Bachelor of Science in Religious Studies',
    'Bachelor of Science in Music',
    'Bachelor of Science in Art',
    'Bachelor of Science in Architecture',
    'Bachelor of Science in Industrial Design',
    'Bachelor of Science in Mechanical Engineering',
    'Bachelor of Science in Electrical Engineering',
    'Bachelor of Science in Civil Engineering',
    'Bachelor of Science in Chemical Engineering',
    'Bachelor of Science in Agricultural Engineering',
    'Bachelor of Science in Industrial Engineering',
    'Bachelor of Science in Environmental Engineering',
    'Bachelor of Science in Mining Engineering',
    'Bachelor of Science in Petroleum Engineering',
    'Bachelor of Science in Naval Architecture and Ocean Engineering',
    'Bachelor of Science in Aerospace Engineering',
    'Bachelor of Science in Biomedical Engineering',
    'Bachelor of Science in Computer Engineering',
  ];
  final List<String> sectionOptions = ['A', 'B', 'C', 'D', 'E'];
  final List<String> yearLevelOptions = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
  ];
  final List<String> departmentOptions = [
    'Computer Science',
    'Information Technology',
    'Engineering',
    'Business',
  ];

  String? _selectedCourse;
  String? _selectedYearLevel;
  String? _selectedSection;
  String? _selectedDepartment;

  Future<void> _register() async {
    if (_formKey.currentState!.validate() && _agreeToTerms) {
      setState(() => _isLoading = true);

      try {
        // Validate that selected values are present
        if (_selectedCourse == null || _selectedCourse!.isEmpty) {
          throw Exception('Please select a course');
        }
        if (_selectedYearLevel == null || _selectedYearLevel!.isEmpty) {
          throw Exception('Please select a year level');
        }

        print('📋 Starting registration process...');
        print('   Email: ${_emailController.text.trim()}');
        print('   Username: ${_usernameController.text.trim()}');
        print('   First Name: ${_firstNameController.text.trim()}');
        print('   Last Name: ${_lastNameController.text.trim()}');
        print('   Course: $_selectedCourse');
        print('   Year Level: $_selectedYearLevel');
        print('   Section: ${_selectedSection ?? "not selected"}');
        print('   Department: ${_selectedDepartment ?? "not selected"}');

        final response = await AuthService.register(
          studentId: '', // Let backend generate it
          email: _emailController.text.trim(),
          password: _passwordController.text,
          username: _usernameController.text.trim(),
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          middleName: _middleNameController.text.trim(),
          course: _selectedCourse ?? '', // Use selected value directly
          yearLevel: _selectedYearLevel ?? '', // Use selected value directly
          section: _selectedSection ?? '', // Use selected value directly
          department: _selectedDepartment ?? '', // Use selected value directly
          college: _collegeController.text.trim(),
          contactNumber: _contactNumberController.text.trim(),
          address: _addressController.text.trim(),
        );

        print('✅ Registration successful!');
        print('🔐 Verification Token: ${response.verificationToken}');
        setState(() => _isLoading = false);

        // Show success message before navigation
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '✅ Registration successful! Check your email for verification code.',
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }

        // Small delay to show the success message
        await Future.delayed(const Duration(milliseconds: 500));

        // Navigate to verification screen
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => VerifyCodeScreen(
                email: _emailController.text.trim(), // Use email from form
                verificationToken: response.verificationToken,
                isPasswordReset: false,
              ),
            ),
          );
        }
      } on BadRequestException catch (e) {
        setState(() => _isLoading = false);
        print('❌ BadRequestException: ${e.message}');

        // Check if registration actually succeeded despite the error
        // Some endpoints return 400 even on success
        _showErrorDialog(
          'Registration Status',
          'There was an issue with the registration response, but your account may have been created.\n\nError: ${e.message}\n\nPlease check your email for the verification code.',
        );
      } on ConflictException catch (e) {
        setState(() => _isLoading = false);
        print('❌ ConflictException: ${e.message}');
        _showErrorDialog(
          'Account Already Exists',
          'An account with this email or username already exists. Please try a different one.',
        );
      } on ValidationException catch (e) {
        setState(() => _isLoading = false);
        print('❌ ValidationException: ${e.message}');
        _showErrorDialog('Validation Error', e.message);
      } on ApiException catch (e) {
        setState(() => _isLoading = false);
        print('❌ ApiException: ${e.message}');
        _showErrorDialog('Registration Failed', e.message);
      } catch (e) {
        setState(() => _isLoading = false);
        print('❌ Unexpected Error: $e');
        _showErrorDialog('Error', e.toString());
      }
    } else if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the terms and conditions'),
        ),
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

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _usernameController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _middleNameController.dispose();
    _courseController.dispose();
    _yearLevelController.dispose();
    _sectionController.dispose();
    _departmentController.dispose();
    _collegeController.dispose();
    _contactNumberController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isMediumScreen = screenWidth < 600;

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
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 12 : 20,
              vertical: isSmallScreen ? 12 : 20,
            ),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 24 : 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Join our community',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 12 : 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isSmallScreen ? 16 : 24),

                // Form Card
                Container(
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
                  child: Padding(
                    padding: EdgeInsets.all(isSmallScreen ? 16 : 25),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Email
                          _buildModernTextField(
                            controller: _emailController,
                            label: 'Email',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!value.contains('@')) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: isSmallScreen ? 12 : 16),

                          // Username
                          _buildModernTextField(
                            controller: _usernameController,
                            label: 'Username',
                            icon: Icons.person_outline,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your username';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: isSmallScreen ? 12 : 16),

                          // First Name & Last Name
                          isMediumScreen
                              ? Column(
                                  children: [
                                    _buildModernTextField(
                                      controller: _firstNameController,
                                      label: 'First Name',
                                      icon: Icons.person_outline,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Required';
                                        }
                                        return null;
                                      },
                                    ),
                                    SizedBox(height: isSmallScreen ? 12 : 16),
                                    _buildModernTextField(
                                      controller: _lastNameController,
                                      label: 'Last Name',
                                      icon: Icons.person_outline,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Required';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: _buildModernTextField(
                                        controller: _firstNameController,
                                        label: 'First Name',
                                        icon: Icons.person_outline,
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildModernTextField(
                                        controller: _lastNameController,
                                        label: 'Last Name',
                                        icon: Icons.person_outline,
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                          SizedBox(height: isSmallScreen ? 12 : 16),

                          // Middle Name (Optional)
                          _buildModernTextField(
                            controller: _middleNameController,
                            label: 'Middle Name (Optional)',
                            icon: Icons.person_outline,
                          ),
                          SizedBox(height: isSmallScreen ? 12 : 16),

                          // Course & Year Level
                          isMediumScreen
                              ? Column(
                                  children: [
                                    _buildDropdown(
                                      label: 'Course',
                                      value: _selectedCourse,
                                      items: courseOptions,
                                      icon: Icons.school_outlined,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedCourse = value;
                                        });
                                      },
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Required';
                                        }
                                        return null;
                                      },
                                    ),
                                    SizedBox(height: isSmallScreen ? 12 : 16),
                                    _buildDropdown(
                                      label: 'Year Level',
                                      value: _selectedYearLevel,
                                      items: yearLevelOptions,
                                      icon: Icons.school_outlined,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedYearLevel = value;
                                        });
                                      },
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Required';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: _buildDropdown(
                                        label: 'Course',
                                        value: _selectedCourse,
                                        items: courseOptions,
                                        icon: Icons.school_outlined,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedCourse = value;
                                          });
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildDropdown(
                                        label: 'Year Level',
                                        value: _selectedYearLevel,
                                        items: yearLevelOptions,
                                        icon: Icons.school_outlined,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedYearLevel = value;
                                          });
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                          SizedBox(height: isSmallScreen ? 12 : 16),

                          // Section & Department
                          isMediumScreen
                              ? Column(
                                  children: [
                                    _buildDropdown(
                                      label: 'Section',
                                      value: _selectedSection,
                                      items: sectionOptions,
                                      icon: Icons.groups_outlined,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedSection = value;
                                        });
                                      },
                                    ),
                                    SizedBox(height: isSmallScreen ? 12 : 16),
                                    _buildDropdown(
                                      label: 'Department',
                                      value: _selectedDepartment,
                                      items: departmentOptions,
                                      icon: Icons.business_outlined,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedDepartment = value;
                                        });
                                      },
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: _buildDropdown(
                                        label: 'Section',
                                        value: _selectedSection,
                                        items: sectionOptions,
                                        icon: Icons.groups_outlined,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedSection = value;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildDropdown(
                                        label: 'Department',
                                        value: _selectedDepartment,
                                        items: departmentOptions,
                                        icon: Icons.business_outlined,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedDepartment = value;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                          SizedBox(height: isSmallScreen ? 12 : 16),

                          // College & Contact
                          isMediumScreen
                              ? Column(
                                  children: [
                                    _buildModernTextField(
                                      controller: _collegeController,
                                      label: 'College',
                                      icon: Icons.business_outlined,
                                    ),
                                    SizedBox(height: isSmallScreen ? 12 : 16),
                                    _buildModernTextField(
                                      controller: _contactNumberController,
                                      label: 'Contact #',
                                      icon: Icons.phone_outlined,
                                      keyboardType: TextInputType.phone,
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: _buildModernTextField(
                                        controller: _collegeController,
                                        label: 'College',
                                        icon: Icons.business_outlined,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildModernTextField(
                                        controller: _contactNumberController,
                                        label: 'Contact #',
                                        icon: Icons.phone_outlined,
                                        keyboardType: TextInputType.phone,
                                      ),
                                    ),
                                  ],
                                ),
                          SizedBox(height: isSmallScreen ? 12 : 16),

                          // Address
                          _buildModernTextField(
                            controller: _addressController,
                            label: 'Address (Optional)',
                            icon: Icons.location_on_outlined,
                            maxLines: 2,
                          ),
                          SizedBox(height: isSmallScreen ? 12 : 16),

                          // Password & Confirm Password
                          isMediumScreen
                              ? Column(
                                  children: [
                                    _buildModernPasswordField(
                                      controller: _passwordController,
                                      label: 'Password',
                                      obscure: _obscurePassword,
                                      onToggle: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Required';
                                        }
                                        if (value.length < 6) {
                                          return 'Min 6 chars';
                                        }
                                        return null;
                                      },
                                    ),
                                    SizedBox(height: isSmallScreen ? 12 : 16),
                                    _buildModernPasswordField(
                                      controller: _confirmPasswordController,
                                      label: 'Confirm Password',
                                      obscure: _obscureConfirmPassword,
                                      onToggle: () {
                                        setState(() {
                                          _obscureConfirmPassword =
                                              !_obscureConfirmPassword;
                                        });
                                      },
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Required';
                                        }
                                        if (value != _passwordController.text) {
                                          return 'No match';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: _buildModernPasswordField(
                                        controller: _passwordController,
                                        label: 'Password',
                                        obscure: _obscurePassword,
                                        onToggle: () {
                                          setState(() {
                                            _obscurePassword =
                                                !_obscurePassword;
                                          });
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required';
                                          }
                                          if (value.length < 6) {
                                            return 'Min 6 chars';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildModernPasswordField(
                                        controller: _confirmPasswordController,
                                        label: 'Confirm',
                                        obscure: _obscureConfirmPassword,
                                        onToggle: () {
                                          setState(() {
                                            _obscureConfirmPassword =
                                                !_obscureConfirmPassword;
                                          });
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required';
                                          }
                                          if (value !=
                                              _passwordController.text) {
                                            return 'No match';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                          SizedBox(height: isSmallScreen ? 16 : 20),

                          // Terms and Conditions
                          _buildTermsCheckbox(),
                          SizedBox(height: isSmallScreen ? 16 : 25),

                          // Register Button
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
                              height: isSmallScreen ? 48 : 55,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _register,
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
                                    : Text(
                                        'Create Account',
                                        style: TextStyle(
                                          fontSize: isSmallScreen ? 14 : 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          SizedBox(height: isSmallScreen ? 12 : 20),

                          // Sign In Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Already have an account?',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: isSmallScreen ? 12 : 14,
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'Sign In',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: isSmallScreen ? 12 : 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: isSmallScreen ? 16 : 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.blue.shade600, size: 20),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildModernPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        prefixIcon: Icon(
          Icons.lock_outline,
          color: Colors.blue.shade600,
          size: 20,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: Colors.blue.shade600,
            size: 20,
          ),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.blue.shade600, size: 20),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
      isExpanded: true, // Prevent overflow
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _buildTermsCheckbox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: _agreeToTerms,
              activeColor: Colors.blue.shade600,
              onChanged: (value) {
                setState(() {
                  _agreeToTerms = value ?? false;
                });
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                children: [
                  const TextSpan(text: 'I agree to the '),
                  TextSpan(
                    text: 'Terms of Service',
                    style: TextStyle(
                      color: Colors.blue.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: TextStyle(
                      color: Colors.blue.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
