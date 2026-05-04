// lib/view/getstarted/screens/getstarted_screen.dart
import 'package:flutter/material.dart';
import 'package:work_by_hour/getStarted/view/widget/get-started-button.dart';
import 'package:work_by_hour/getStarted/view/widget/get-started-content-section.dart';
import 'package:work_by_hour/getStarted/view/widget/get-started-logo-section.dart';
import 'package:work_by_hour/sign-up/view/screen/sign-up-screen.dart';

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6A11CB),
              Color(0xFF2575FC),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Logo and Arabic text section
            const Expanded(
              flex: 2,
              child: GetStartedLogoSection(),
            ),
            
            // English text and tagline section
            Expanded(
              flex: 1,
              child: GetStartedContentSection(),
            ),
            
            // Get Started Button
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0, left: 20, right: 20),
              child: GetStartedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignUpScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}