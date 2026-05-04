// lib/roleSelection/widget/role-selection-header.dart
import 'package:flutter/material.dart';

class RoleSelectionHeader extends StatelessWidget {
  const RoleSelectionHeader({super.key});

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
        
        const SizedBox(height: 25),
        
        // Title - Choose Your Role
        const Text(
          'Choose Your Role',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        
        // Arabic Title
        const Text(
          'اختر دورك',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            height: 1.5,
          ),
        ),
        
        const SizedBox(height: 10),
        
        // Subtitle
        Text(
          'Select how you want to use SA\'I',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}