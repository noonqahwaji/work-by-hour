// lib/home/view/screen/home-screen.dart
import 'package:flutter/material.dart';
import 'package:work_by_hour/home/view/widgets/bottom-navigation-bar.dart';
import 'package:work_by_hour/home/view/widgets/category-chip.dart';
import 'package:work_by_hour/home/view/widgets/home-header.dart';
import 'package:work_by_hour/home/view/widgets/job-card.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with search and profile
            const HomeHeader(),
            
            // Categories Section
            _buildCategoriesSection(),
            
            // Featured Jobs Section
            _buildFeaturedJobsSection(),
            
            // Nearby Jobs Section
            _buildNearbyJobsSection(),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }

  Widget _buildCategoriesSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Categories',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: const [
                CategoryChip(
                  icon: Icons.construction,
                  label: 'Construction',
                  isSelected: true,
                ),
                SizedBox(width: 10),
                CategoryChip(
                  icon: Icons.cleaning_services,
                  label: 'Cleaning',
                  isSelected: false,
                ),
                SizedBox(width: 10),
                CategoryChip(
                  icon: Icons.delivery_dining,
                  label: 'Delivery',
                  isSelected: false,
                ),
                SizedBox(width: 10),
                CategoryChip(
                  icon: Icons.computer,
                  label: 'Tech Support',
                  isSelected: false,
                ),
                SizedBox(width: 10),
                CategoryChip(
                  icon: Icons.design_services,
                  label: 'Design',
                  isSelected: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedJobsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Featured Jobs',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'See all',
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: const [
                JobCard(
                  jobTitle: 'House Cleaning',
                  company: 'CleanPro Services',
                  location: 'Downtown',
                  salary: '\$25/hr',
                  isUrgent: true,
                  icon: Icons.cleaning_services,
                  color: Color(0xFF4CAF50),
                ),
                SizedBox(width: 15),
                JobCard(
                  jobTitle: 'Food Delivery',
                  company: 'QuickBites',
                  location: 'West District',
                  salary: '\$18/hr',
                  isUrgent: false,
                  icon: Icons.delivery_dining,
                  color: Color(0xFFFF9800),
                ),
                SizedBox(width: 15),
                JobCard(
                  jobTitle: 'App Developer',
                  company: 'TechSolutions Inc',
                  location: 'Tech Park',
                  salary: '\$45/hr',
                  isUrgent: true,
                  icon: Icons.code,
                  color: Color(0xFF2196F3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyJobsSection() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Nearby Jobs',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'See all',
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Expanded(
              child: ListView(
                children: const [
                  JobCard(
                    jobTitle: 'Electrician Needed',
                    company: 'HomeFix Electrical',
                    location: '2 km away',
                    salary: '\$35/hr',
                    isUrgent: true,
                    icon: Icons.electrical_services,
                    color: Color(0xFFFFC107),
                    isList: true,
                  ),
                  SizedBox(height: 15),
                  JobCard(
                    jobTitle: 'Warehouse Assistant',
                    company: 'Logistics Pro',
                    location: '5 km away',
                    salary: '\$22/hr',
                    isUrgent: false,
                    icon: Icons.inventory,
                    color: Color(0xFF9C27B0),
                    isList: true,
                  ),
                  SizedBox(height: 15),
                  JobCard(
                    jobTitle: 'Gardening Help',
                    company: 'GreenThumb Services',
                    location: '3 km away',
                    salary: '\$20/hr',
                    isUrgent: false,
                    icon: Icons.grass,
                    color: Color(0xFF4CAF50),
                    isList: true,
                  ),
                  SizedBox(height: 15),
                  JobCard(
                    jobTitle: 'Tutoring - Math',
                    company: 'LearnSmart Academy',
                    location: '4 km away',
                    salary: '\$30/hr',
                    isUrgent: true,
                    icon: Icons.school,
                    color: Color(0xFF2196F3),
                    isList: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}