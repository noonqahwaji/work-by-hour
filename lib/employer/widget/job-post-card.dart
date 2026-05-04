// lib/employer/view/widgets/job-post-card.dart
import 'package:flutter/material.dart';

class JobPostCard extends StatelessWidget {
  final String jobTitle;
  final int applicants;
  final int views;
  final String postedDate;
  final String salary;
  final String status;

  const JobPostCard({
    super.key,
    required this.jobTitle,
    required this.applicants,
    required this.views,
    required this.postedDate,
    required this.salary,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    
    switch (status) {
      case 'active':
        statusColor = Colors.green;
        break;
      case 'closed':
        statusColor = Colors.red;
        break;
      case 'draft':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Job title and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    jobTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Job details
            Row(
              children: [
                // REMOVED const from Icon
                Icon(Icons.attach_money_outlined, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                // REMOVED const from Text
                Text(
                  salary,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 16),
                // REMOVED const from Icon
                Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                // REMOVED const from Text
                Text(
                  postedDate,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Applicants and Views
            Row(
              children: [
                // REMOVED const from Icon
                Icon(Icons.people_outline, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                // REMOVED const from Text
                Text(
                  '$applicants applicants',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 16),
                // REMOVED const from Icon
                Icon(Icons.remove_red_eye_outlined, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                // REMOVED const from Text
                Text(
                  '$views views',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    // View applicants
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF2575FC),
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Row(
                    children: [
                      Text('View', style: TextStyle(fontSize: 12)),
                      Icon(Icons.chevron_right, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}