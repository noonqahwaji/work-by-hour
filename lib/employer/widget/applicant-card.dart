import 'package:flutter/material.dart';
import 'package:work_by_hour/employer/view/screen/ApplicantProfileScreen.dart';

class ApplicantCard extends StatelessWidget {
  final Map<String, dynamic> applicantData;
  final VoidCallback onActionPressed;

  const ApplicantCard({
    super.key,
    required this.applicantData,
    required this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    final user = applicantData['user'] ?? {};
    final job = applicantData['job'] ?? {};
    final status = applicantData['status'] ?? 'pending';

    Color statusColor;
    switch (status) {
      case 'hired':
        statusColor = Colors.green;
        break;
      case 'rejected':
        statusColor = Colors.red;
        break;
      case 'interview':
        statusColor = Colors.purple;
        break;
      case 'pending':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.blue;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  user['name'] ?? 'Unknown User',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                        fontSize: 10,
                        color: statusColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "Applied for: ${job['title'] ?? 'N/A'}",
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ApplicantProfileScreen(applicant: applicantData),
                        ),
                      );
                    },
                    child: const Text('View Profile'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onActionPressed,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2575FC)),
                    child: const Text('Action',
                        style: TextStyle(color: Colors.white)),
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
