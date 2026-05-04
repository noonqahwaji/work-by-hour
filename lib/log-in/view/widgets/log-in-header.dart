// lib/login/widget/login-header.dart
import 'package:flutter/material.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Arabic Text
        const Text(
          'ساعي',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2575FC),
          ),
        ),
        
        const SizedBox(height: 10),
        
        // SA'I logo
        Text(
          "SA'I",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Colors.blue[900],
            letterSpacing: 2,
          ),
        ),
        
        const SizedBox(height: 5),
        
        Text(
          'Hourly Jobs Made Easy',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Login Title
        const Text(
          'Welcome Back',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 10),
        
        Text(
          'Sign in to your account',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}