import 'package:flutter/material.dart';
import 'job-seeker-home-screen.dart';
import 'job-seeker-search-screen.dart';
import 'job-seeker-applications-screen.dart';
import 'job-seeker-messages-screen.dart';
import 'job-seeker-profile-screen.dart';
import '../../widget/job-seeker-bottom-nav.dart';

class JobSeekerMainScreen extends StatefulWidget {
  const JobSeekerMainScreen({super.key});

  @override
  State<JobSeekerMainScreen> createState() => _JobSeekerMainScreenState();
}

class _JobSeekerMainScreenState extends State<JobSeekerMainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    JobSeekerHomeScreen(),
    JobSeekerSearchScreen(),
    JobSeekerApplicationsScreen(),
    JobSeekerMessagesScreen(),
    JobSeekerProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _screens[_selectedIndex],
      bottomNavigationBar: JobSeekerBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}