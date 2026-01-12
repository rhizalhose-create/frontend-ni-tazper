import 'package:flutter/material.dart';
import 'package:attendance_systems/screens/login_screen.dart';
import 'package:attendance_systems/screens/forgot_password_screen.dart';
import 'package:attendance_systems/screens/verify_code_screen.dart';
import 'package:attendance_systems/screens/reset_password_screen.dart';
import 'package:attendance_systems/screens/register_screen.dart';



void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login System',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}