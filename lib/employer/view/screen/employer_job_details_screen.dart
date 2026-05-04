import 'package:flutter/material.dart';
import 'package:work_by_hour/services/api_service.dart';

class EmployerJobDetailsScreen extends StatefulWidget {
  final String jobId;

  const EmployerJobDetailsScreen({super.key, required this.jobId});

  @override
  State<EmployerJobDetailsScreen> createState() =>
      _EmployerJobDetailsScreenState();
}

class _EmployerJobDetailsScreenState extends State<EmployerJobDetailsScreen> {
  final ApiService _apiService = ApiService();
  late Future<dynamic> _jobDetailsFuture;

  @override
  void initState() {
    super.initState();
    // استدعاء الدالة التي عدلناها في ApiService
    _jobDetailsFuture = _apiService.getJobDetails(widget.jobId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Job Details',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: FutureBuilder<dynamic>(
        future: _jobDetailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return _buildErrorState();
          } else if (!snapshot.hasData) {
            return const Center(child: Text("No data found"));
          }

          // البيانات القادمة من Laravel (بعد الدخول لـ response.data['data'])
          final data = snapshot.data;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCard(data),
                const SizedBox(height: 20),
                _buildStatisticsRow(data),
                const SizedBox(height: 20),
                _buildDetailSection("Description", data['description']),
                _buildDetailSection("Requirements", data['requirements']),
                _buildDetailSection("Benefits", data['benefits']),
                // const SizedBox(height: 30),
                // _buildManageApplicantsButton(),
                // const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(dynamic data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _badge(data['job_type'] ?? 'N/A', Colors.blue),
              _badge(data['status']?.toUpperCase() ?? 'ACTIVE', Colors.green),
            ],
          ),
          const SizedBox(height: 15),
          Text(data['title'] ?? 'No Title',
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _iconText(Icons.location_on_outlined, data['location'] ?? 'N/A'),
          const SizedBox(height: 8),
          _iconText(Icons.account_tree_outlined,
              "Experience: ${data['experience_level'] ?? 'Not set'}"),
          const SizedBox(height: 8),
          _iconText(
              Icons.attach_money, "Salary: ${data['salary'] ?? 'Negotiable'}"),
        ],
      ),
    );
  }

  Widget _buildStatisticsRow(dynamic data) {
    return Row(
      children: [
        _statItem("Applicants", data['applicants_count']?.toString() ?? "0",
            Icons.people, Colors.orange),
        const SizedBox(width: 12),
        _statItem("Hired", data['hired_count']?.toString() ?? "0",
            Icons.verified_user, Colors.green),
      ],
    );
  }

  Widget _statItem(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, dynamic content) {
    // غيرنا النوع هنا لـ dynamic
    if (content == null) return const SizedBox.shrink();

    String displayContent = "";

    if (content is List) {
      // إذا كانت مصفوفة، ندمجها مع إضافة نقطة في بداية كل سطر
      displayContent = content.map((e) => "• $e").join('\n');
    } else {
      displayContent = content.toString();
    }

    if (displayContent.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(displayContent,
              style: TextStyle(
                  color: Colors.grey.shade800, fontSize: 15, height: 1.6)),
        ],
      ),
    );
  }

  Widget _buildManageApplicantsButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: () {
          // هنا يمكنك الربط مع شاشة المتقدمين لاحقاً
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2575FC),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text("Manage Applicants",
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
      ),
    );
  }

  // أدوات مساعدة (Helper Widgets)
  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6)),
      child: Text(text,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _iconText(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          const Text("Could not load job details"),
          TextButton(
              onPressed: () => setState(() {
                    _jobDetailsFuture = _apiService.getJobDetails(widget.jobId);
                  }),
              child: const Text("Try Again")),
        ],
      ),
    );
  }
}
