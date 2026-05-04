import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class JobSeekerApplicationsScreen extends StatefulWidget {
  const JobSeekerApplicationsScreen({super.key});

  @override
  State<JobSeekerApplicationsScreen> createState() =>
      _JobSeekerApplicationsScreenState();
}

class _JobSeekerApplicationsScreenState
    extends State<JobSeekerApplicationsScreen> {
  List<dynamic> _applications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyApplications();
  }

  Future<void> _fetchMyApplications() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/seeker/my-applications'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // --- طباعات التشخيص ---
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
      // ----------------------

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _applications = data['data'] ?? [];
          _isLoading = false;
        });
      } else {
        print("Server Error Alert: ${response.body}");
        setState(() => _isLoading = false);
      }
    } catch (e, stacktrace) {
      print("Flutter Crash Error: $e");
      print(
          "Stacktrace: $stacktrace"); // لمعرفة السطر الذي تسبب بالخطأ في فلاتر
      setState(() => _isLoading = false);
    }
  }

  // ألوان الحالة متناسقة مع الهوم (درجات الأزرق والأخضر)
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.blueAccent;
      case 'interview':
        return Colors.indigo;
      case 'hired':
        return const Color(0xFF4CAF50); // أخضر متناسق
      case 'rejected':
        return Colors.redAccent;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // خلفية بيضاء كما طلبت
      appBar: AppBar(
        title: const Text('My Applications',
            style: TextStyle(
                color: Color(0xFF0D47A1), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchMyApplications,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _applications.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _applications.length,
                    itemBuilder: (context, index) {
                      final app = _applications[index];
                      final job = app['job'];
                      final String status = app['status'] ?? 'pending';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          // بطاقة بلون أزرق فاتح جداً أو تدرج ناعم
                          color: const Color(0xFFF0F7FF),
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: Colors.blue.withOpacity(0.1)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withAlpha(15),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      job?['title'] ?? 'Position',
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1A237E),
                                      ),
                                    ),
                                  ),
                                  _buildStatusBadge(status),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.monetization_on_outlined,
                                      size: 16, color: Color(0xFF2E7D32)),
                                  const SizedBox(width: 4),
                                  Text(
                                    "${job?['salary'] ?? '0'}\$/hr",
                                    style: const TextStyle(
                                        color: Color(0xFF2E7D32),
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(width: 20),
                                  const Icon(Icons.location_on_outlined,
                                      size: 16, color: Colors.blue),
                                  const SizedBox(width: 4),
                                  Text(
                                    job?['location'] ?? 'Remote',
                                    style: const TextStyle(
                                        color: Colors.blueGrey, fontSize: 13),
                                  ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(
                                    color: Colors.white,
                                    thickness:
                                        1.5), // فاصل أبيض يعطي شكلاً نظيفاً
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today_outlined,
                                      size: 14, color: Colors.grey),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Applied: ${app['created_at'] != null ? app['created_at'].toString().substring(0, 10) : 'Recent'}",
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.work_outline, size: 60, color: Colors.blue[100]),
          const SizedBox(height: 16),
          const Text("No applications yet",
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
