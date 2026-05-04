import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_by_hour/employer/view/screen/post_job_screen.dart';
import 'package:work_by_hour/employer/widget/employer-header.dart';
import 'package:work_by_hour/employer/widget/quick-stats-card.dart';

class EmployerHomeScreen extends StatefulWidget {
  const EmployerHomeScreen({super.key});

  @override
  State<EmployerHomeScreen> createState() => _EmployerHomeScreenState();
}

class _EmployerHomeScreenState extends State<EmployerHomeScreen> {
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _dashboardData;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  // دالة جلب البيانات مدمجة مباشرة في الصفحة
  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      // تأكد من صحة الرابط والـ IP الخاص بجهازك
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/employer/dashboard/overview'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        setState(() {
          _dashboardData = responseData['data'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = "خطأ في السيرفر: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "تعذر الاتصال بالسيرفر: $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _fetchData,
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!),
            ElevatedButton(
                onPressed: _fetchData, child: const Text("إعادة المحاولة")),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          EmployerHeader(
            companyName: 'ساعي - صاحب العمل',
            onCreateJob: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PostJobScreen()),
              );
            },
          ),

          // قسم الإحصائيات
          _buildQuickStats(_dashboardData),

          // القسم الجديد: أحدث الوظائف المنشورة
          _buildLatestJobsSection(_dashboardData?['latest_jobs']),

          const SizedBox(height: 70),
        ],
      ),
    );
  }

  Widget _buildQuickStats(Map<String, dynamic>? data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: QuickStatsCard(
                      title: 'Active Jobs',
                      value: '${data?['active_jobs'] ?? 0}',
                      icon: Icons.work_outline,
                      color: Colors.green)),
              const SizedBox(width: 12),
              Expanded(
                  child: QuickStatsCard(
                      title: 'Applicants',
                      value: '${data?['applicants'] ?? 0}',
                      icon: Icons.people_outline,
                      color: Colors.blue)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: QuickStatsCard(
                      title: 'Interviews',
                      value: '${data?['interviews'] ?? 0}',
                      icon: Icons.calendar_today,
                      color: Colors.orange)),
              const SizedBox(width: 12),
              Expanded(
                  child: QuickStatsCard(
                      title: 'Hired',
                      value: '${data?['hired'] ?? 0}',
                      icon: Icons.verified,
                      color: Colors.purple)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLatestJobsSection(List<dynamic>? jobs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('My Latest Job Posts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (jobs == null || jobs.isEmpty)
            const Text("لا يوجد وظائف منشورة حالياً")
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: jobs.length,
              itemBuilder: (context, index) {
                final job = jobs[index];
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFF1F8E9),
                      child: Icon(Icons.business_center,
                          color: Colors.green, size: 20),
                    ),
                    title: Text(job['title'] ?? 'No Title',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Status: ${job['status']}"),
                    trailing: const Icon(Icons.info_outline,
                        size: 18, color: Colors.grey),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
