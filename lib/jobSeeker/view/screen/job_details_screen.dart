import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_by_hour/jobSeeker/view/screen/chat_screen.dart';

class JobDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> job;

  const JobDetailsScreen({super.key, required this.job});

  // Function to show success message
  void _showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade400,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Function to show error message
  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _startConversation(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      _showErrorSnackBar(context, "Please login first");
      return;
    }

    final String companyName =
        (job['user'] != null && job['user']['name'] != null)
            ? job['user']['name']
            : "Unknown Company";

    final receiverId =
        job['user_id'] ?? (job['user'] != null ? job['user']['id'] : null);

    if (receiverId == null) {
      _showErrorSnackBar(context, "Employer data not found");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/conversations'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'receiver_id': receiverId.toString(),
        },
      );

      final result = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final conversationId = result['conversation_id'];

        if (!context.mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              conversationId: conversationId,
              receiverName: companyName,
            ),
          ),
        );
      } else {
        _showErrorSnackBar(
            context, result['message'] ?? "Failed to start conversation");
      }
    } catch (e) {
      _showErrorSnackBar(context, "Connection error");
    }
  }

  // Submit Application Function
  Future<void> submitApplication(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      _showErrorSnackBar(context, "Session expired, please login again");
      return;
    }

    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()));

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/jobs/apply'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'job_id': job['id'].toString(),
          'cover_letter': 'Quick application via mobile app',
        },
      );

      if (!context.mounted) return;
      Navigator.pop(context); // Close Loading

      final result = json.decode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        _showSuccessSnackBar(context, "Applied Successfully!");
      } else if (response.statusCode == 401) {
        _showErrorSnackBar(context, "Unauthorized, please login again");
      } else {
        _showErrorSnackBar(context, result['message'] ?? "Application failed");
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      _showErrorSnackBar(context, "Server connection error");
    }
  }

  @override
  Widget build(BuildContext context) {
    final String companyName =
        (job['user'] != null && job['user']['name'] != null)
            ? job['user']['name']
            : "Unknown Company";

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF455A64), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Job Details",
            style: TextStyle(
                color: Color(0xFF455A64),
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderSection(companyName),
              const SizedBox(height: 20),
              _buildQuickInfoGrid(),
              const SizedBox(height: 25),
              _buildSectionCard(
                title: "Job Description",
                content: job['description'] ?? '',
                icon: Icons.notes_rounded,
                iconColor: Colors.blue.shade300,
              ),
              if (job['requirements'] != null)
                _buildListSection(
                  title: "Requirements",
                  items: job['requirements'],
                  icon: Icons.checklist_rtl_rounded,
                  accentColor: Colors.orange.shade300,
                ),
              if (job['benefits'] != null)
                _buildListSection(
                  title: "Benefits",
                  items: job['benefits'],
                  icon: Icons.card_giftcard_rounded,
                  accentColor: Colors.green.shade300,
                ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
      bottomSheet: _buildApplyBottomBar(context),
    );
  }

  Widget _buildHeaderSection(String company) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          job['title'] ?? '',
          style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263238)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10)),
              child:
                  Icon(Icons.business, color: Colors.blue.shade400, size: 18),
            ),
            const SizedBox(width: 12),
            Text(company,
                style: TextStyle(
                    fontSize: 14,
                    color: Colors.blueGrey.shade600,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickInfoGrid() {
    return Row(
      children: [
        _infoCard("Location", job['location'] ?? 'N/A',
            Icons.location_on_rounded, Colors.red.shade50, Colors.red.shade300),
        const SizedBox(width: 10),
        _infoCard("Salary", "${job['salary']}\$", Icons.monetization_on_rounded,
            Colors.green.shade50, Colors.green.shade300),
        const SizedBox(width: 10),
        _infoCard(
            "Experience",
            job['experience_level'] ?? 'N/A',
            Icons.bar_chart_rounded,
            Colors.purple.shade50,
            Colors.purple.shade300),
      ],
    );
  }

  Widget _infoCard(String label, String value, IconData icon, Color bgColor,
      Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white)),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF37474F))),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
      {required String title,
      required String content,
      required IconData icon,
      required Color iconColor}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Text(title,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF37474F))),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: Color(0xFFF1F1F1)),
          ),
          Text(content,
              style: const TextStyle(
                  fontSize: 13, height: 1.6, color: Color(0xFF546E7A))),
        ],
      ),
    );
  }

  Widget _buildListSection(
      {required String title,
      required dynamic items,
      required IconData icon,
      required Color accentColor}) {
    final List list = items is List ? items : [];
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 20),
              const SizedBox(width: 10),
              Text(title,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF37474F))),
            ],
          ),
          const SizedBox(height: 15),
          ...list.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                            color: accentColor, shape: BoxShape.circle)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(item.toString(),
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF546E7A)))),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildApplyBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))
        ],
      ),
      child: Row(
        children: [
          // Chat Button
          Container(
            height: 54,
            width: 54,
            margin: const EdgeInsets.only(right: 15),
            child: ElevatedButton(
              onPressed: () => _startConversation(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade50,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              child: Icon(Icons.chat_bubble_outline_rounded,
                  color: Colors.blue.shade700, size: 24),
            ),
          ),

          // Apply Button
          Expanded(
            child: ElevatedButton(
              onPressed: () => submitApplication(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("Apply Now",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
