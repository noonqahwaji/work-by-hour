import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:work_by_hour/jobSeeker/view/screen/job_details_screen.dart';
import '../../widget/job-seeker-job-card.dart'; // تأكد من المسار لاستخدام بطاقات الوظائف

class CategoryJobsScreen extends StatefulWidget {
  final String categoryName;
  const CategoryJobsScreen({super.key, required this.categoryName});

  @override
  State<CategoryJobsScreen> createState() => _CategoryJobsScreenState();
}

class _CategoryJobsScreenState extends State<CategoryJobsScreen> {
  // هنا سنضع قائمة الوظائف لاحقاً
  List<dynamic> jobs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchJobs();
  }

  // محاكاة لجلب البيانات حتى نربط الـ API
  // داخل ملف category_jobs_screen.dart

  Future<void> _fetchJobs() async {
    try {
      // ملاحظة: استبدل localhost بـ 10.0.2.2 إذا كنت تستخدم محاكي أندرويد
      final response = await http.get(
        Uri.parse(
            'http://10.0.2.2:8000/api/seeker/jobs?category=${widget.categoryName}'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          jobs = data['data']; // مصفوفة الوظائف القادمة من السيرفر
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Jobs: ${widget.categoryName}'),
        backgroundColor: Colors.blue[800], // اللون الأزرق المفضل لديك
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator()) // شكل التحميل
          : jobs.isEmpty
              ? _buildEmptyState() // إذا لم توجد وظائف
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: jobs.length,
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => JobDetailsScreen(job: job),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CompactJobListCard(
                          jobTitle: job['title'] ?? 'No Title',
                          company: "Company ID: ${job['user_id']}",
                          location: job['location'] ?? 'Remote',
                          salary: "${job['salary']}\$ /hr",
                          timePosted:
                              "Posted at ${job['created_at'].toString().substring(0, 10)}",
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No jobs found in ${widget.categoryName} yet.',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }
}
