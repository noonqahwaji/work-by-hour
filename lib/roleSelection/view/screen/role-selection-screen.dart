// lib/roleSelection/view/screen/role-selection-screen.dart
import 'package:flutter/material.dart';
import 'package:work_by_hour/log-in/view/screen/log-in-screen.dart';
import 'package:work_by_hour/roleSelection/widget/role-card.dart';
import 'package:work_by_hour/roleSelection/widget/role-continue-button.dart';
import 'package:work_by_hour/roleSelection/widget/role-selection-header.dart';
import '../../../home/view/screen/home-screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? _selectedRole;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header
              const RoleSelectionHeader(),
              
              const SizedBox(height: 30),
              
              // Job Seeker Card
              RoleCard(
                titleEnglish: 'Job Seeker',
                titleArabic: 'باحث عن عمل',
                descriptionEnglish: 'Find hourly jobs and projects easily.',
                descriptionArabic: 'ابحث عن الوظائف والمشاريع بالساعة بسهولة.',
                icon: Icons.work_outline,
                iconColor: const Color(0xFF4CAF50),
                isSelected: _selectedRole == 'job_seeker',
                onTap: () {
                  setState(() {
                    _selectedRole = 'job_seeker';
                  });
                },
              ),
              
              const SizedBox(height: 20),
              
              // Employer Card
              RoleCard(
                titleEnglish: 'Employer / صاحب عمل',
                titleArabic: '',
                descriptionEnglish: 'Post jobs and hire talent quickly.',
                descriptionArabic: 'انشر الوظائف، ووظف المواهب بسرعة.',
                icon: Icons.business_center_outlined,
                iconColor: const Color(0xFF2196F3),
                isSelected: _selectedRole == 'employer',
                onTap: () {
                  setState(() {
                    _selectedRole = 'employer';
                  });
                },
              ),
              
              const SizedBox(height: 30),
              
              // Continue Button
              RoleContinueButton(
                isEnabled: _selectedRole != null,
                selectedRole: _selectedRole,
                onPressed: _selectedRole != null
                    ? () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomeScreen(),
                          ),
                        );
                      }
                    : null,
              ),
              
              const SizedBox(height: 20),
              
              // Login Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(color: Colors.grey),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              // Arabic Login Text
              Text(
                'لديك حساب بالفعل؟ سجل الدخول.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}