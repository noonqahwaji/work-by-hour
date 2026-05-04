import 'package:flutter/material.dart';
import 'package:work_by_hour/employer/view/screen/employer-home-screen.dart';
import 'package:work_by_hour/employer/view/screen/employer-jobs-screen.dart';
import 'package:work_by_hour/employer/view/screen/employer-applicants-screen.dart';
import 'package:work_by_hour/employer/view/screen/employer-messages-screen.dart';
import 'package:work_by_hour/employer/view/screen/employer-analytics-screen.dart';
import 'package:work_by_hour/employer/widget/employer-bottom-nav.dart';

class EmployerMainScreen extends StatefulWidget {
  const EmployerMainScreen({super.key});

  @override
  State<EmployerMainScreen> createState() => _EmployerMainScreenState();
}

class _EmployerMainScreenState extends State<EmployerMainScreen> {
  int _selectedIndex = 0;

  // List of all employer screens
  final List<Widget> _screens = [
    const EmployerHomeScreen(),      // Index 0 - Home/Dashboard
    const EmployerJobsScreen(),      // Index 1 - Jobs Management
    const EmployerApplicantsScreen(), // Index 2 - Applicants
    const EmployerMessagesScreen(),   // Index 3 - Messages
    const EmployerAnalyticsScreen(),  // Index 4 - Analytics
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: EmployerBottomNav(
        initialIndex: _selectedIndex,
        onIndexChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}