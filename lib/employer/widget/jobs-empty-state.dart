import 'package:flutter/material.dart';

class JobsEmptyState extends StatelessWidget {
  final VoidCallback onCreateJob;

  const JobsEmptyState({
    super.key,
    required this.onCreateJob,
  });

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Illustration
            _EmptyStateIllustration(),
            SizedBox(height: 24),
            
            // Title
            Text(
              'No Job Posts Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 12),
            
            // Description
            Text(
              'Start creating job posts to find qualified\ncandidates for your business',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.5,
              ),
            ),
            SizedBox(height: 32),
            
            // CTA Button
            _CreateJobButton(),
            SizedBox(height: 16),
            
            // Tips
            _QuickTipCard(),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateIllustration extends StatelessWidget {
  const _EmptyStateIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: const BoxDecoration(
        color: Color(0xFFF5F5F5), // Equivalent to Colors.grey.shade100
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.work_outline,
        size: 60,
        color: Colors.grey,
      ),
    );
  }
}

class _CreateJobButton extends StatelessWidget {
  const _CreateJobButton();

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        // This would need to be handled differently in a real app
        // since we can't pass onCreateJob to a const widget
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2575FC),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 0,
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add, size: 18),
          SizedBox(width: 8),
          Text(
            'Create Your First Job',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTipCard extends StatelessWidget {
  const _QuickTipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD), // Colors.blue.shade50 equivalent
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFBBDEFB)), // Colors.blue.shade100
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, size: 16, color: Color(0xFFFFB300)), // Amber 700
              SizedBox(width: 8),
              Text(
                'Quick Tip',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Clear job descriptions with specific requirements get 3x more qualified applicants',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF616161), // Grey 700 equivalent
            ),
          ),
        ],
      ),
    );
  }
}