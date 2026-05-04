import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ApplicantProfileScreen extends StatelessWidget {
  final Map<String, dynamic> applicant;

  const ApplicantProfileScreen({super.key, required this.applicant});

  @override
  Widget build(BuildContext context) {
    final user = applicant['user'] ?? {};
    final String fullName = user['full_name'] ?? user['name'] ?? 'N/A';
    final String email = user['email'] ?? 'No email';
    final String phone = user['phone'] ?? 'No phone number';
    final String coverLetter =
        applicant['cover_letter'] ?? 'No cover letter provided.';

    // جلب القوائم الجديدة من البيانات المستلمة
    final List skills = user['skills'] ?? [];
    final List experiences = user['experiences'] ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Applicant Details"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. الرأس
            Center(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 45,
                    backgroundColor: Color(0xFF2575FC),
                    child: Icon(Icons.person, size: 45, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(fullName,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 2. معلومات التواصل
            _buildSectionTitle("Contact Info"),
            _buildInfoTile(Icons.email_outlined, "Email", email),
            _buildInfoTile(Icons.phone_android_outlined, "Phone", phone),

            const Divider(height: 40),

            // 3. المهارات (Skills) بصيغة Chips
            _buildSectionTitle("Skills"),
            const SizedBox(height: 8),
            skills.isEmpty
                ? const Text("No skills listed")
                : Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: skills
                        .map((s) => Chip(
                              label: Text(s['name'],
                                  style: const TextStyle(fontSize: 12)),
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                            ))
                        .toList(),
                  ),

            const Divider(height: 40),

            // 4. الخبرات (Experiences) بصيغة Timeline بسيط
            _buildSectionTitle("Work Experience"),
            const SizedBox(height: 12),
            experiences.isEmpty
                ? const Text("No experience listed")
                : Column(
                    children: experiences
                        .map((exp) => _buildExperienceItem(exp))
                        .toList(),
                  ),

            const Divider(height: 40),

            // 5. الرسالة التعريفية
            _buildSectionTitle("Cover Letter"),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Text(coverLetter,
                  style: const TextStyle(fontSize: 14, height: 1.5)),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ويدجت عنوان القسم
  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: const TextStyle(
            fontSize: 17, fontWeight: FontWeight.bold, color: Colors.blueGrey));
  }

  // تصميم عنصر الخبرة الواحدة
  Widget _buildExperienceItem(Map<String, dynamic> exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.business, color: Colors.blue, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exp['job_title'],
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                Text(exp['company_name'],
                    style:
                        TextStyle(color: Colors.blue.shade700, fontSize: 13)),
                Text(
                    "${exp['start_date']} - ${exp['is_current'] == 1 ? 'Present' : exp['end_date'] ?? ''}",
                    style:
                        TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                if (exp['description'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(exp['description'],
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black87)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF2575FC)),
          const SizedBox(width: 12),
          Text("$label: ",
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
