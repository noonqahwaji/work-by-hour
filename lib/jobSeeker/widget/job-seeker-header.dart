// Update in lib/jobSeeker/widget/job-seeker-header.dart
import 'package:flutter/material.dart';

class JobSeekerHeader extends StatelessWidget {
  const JobSeekerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12), // Reduced padding
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title - smaller
          const Text(
            'Find Your Next Job',
            style: TextStyle(
              fontSize: 14, // Smaller
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10), // Reduced spacing
          // Search Bar - more compact
          Container(
            height: 36, // Fixed height
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Icon(Icons.search,
                      color: Colors.grey.shade500, size: 16), // Smaller
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search jobs, skills, or location...',
                        hintStyle: TextStyle(
                          fontSize: 12, // Smaller
                          color: Colors.grey.shade500,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10), // Reduced spacing
          // Stats Bar - more compact
          Container(
            height: 50, // Fixed height
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem('5', 'Applied'),
                  _buildDivider(),
                  _buildStatItem('1', 'Interviews'),
                  _buildDivider(),
                  _buildStatItem('1', 'Offers'),
                  _buildDivider(),
                  _buildStatItem('\$10', 'Earned'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 12, // Smaller
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 1), // Minimal spacing
        Text(
          label,
          style: TextStyle(
            fontSize: 9, // Smaller
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 16, // Shorter
      color: Colors.blue.shade200,
    );
  }
}
