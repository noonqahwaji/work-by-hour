// lib/signUp/widget/sign-up-header.dart
import 'package:flutter/material.dart';

class SignUpHeader extends StatelessWidget {
  const SignUpHeader({super.key});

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
        
        // Sign Up Title
        const Text(
          'Create Account',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 10),
        
        Text(
          'Join thousands of workers and employers',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}