import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:work_by_hour/jobSeeker/view/screen/category_jobs_screen.dart';
import 'package:work_by_hour/jobSeeker/view/screen/job_details_screen.dart';
import '../../widget/job-seeker-header.dart';
import '../../widget/job-category-card.dart';
import '../../widget/job-seeker-job-card.dart';

class JobSeekerHomeScreen extends StatefulWidget {
  const JobSeekerHomeScreen({super.key});

  @override
  State<JobSeekerHomeScreen> createState() => _JobSeekerHomeScreenState();
}

class _JobSeekerHomeScreenState extends State<JobSeekerHomeScreen> {
  List<dynamic> latestJobs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLatestJobs();
  }

  // دالة جلب البيانات من السيرفر
  Future<void> _fetchLatestJobs() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/seeker/latest-jobs'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // التأكد من أن المفتاح data موجود وأنه قائمة
        if (responseData.containsKey('data') && responseData['data'] is List) {
          setState(() {
            latestJobs = responseData['data'];
            isLoading = false; // إيقاف التحميل
          });
        } else {
          debugPrint("Data key not found or not a list");
          setState(() => isLoading = false);
        }
      } else {
        debugPrint("Server Error: ${response.statusCode}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching jobs: $e");
      // أهم سطر: تأكد من إيقاف التحميل حتى عند حدوث خطأ في الاتصال
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: _fetchLatestJobs,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // الهيدر العلوي
              const JobSeekerHeader(),

              // قسم التصنيفات
              _buildCategoriesSection(context),

              // قسم الوظائف العاجلة (العرضي)
              _buildUrgentJobsSection(),

              // قسم التوصيات (الطولي) - لملء المساحة الفارغة
              _buildRecommendedJobsSection(),

              // مسافة أمان في الأسفل
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Categories',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                  child: _categoryCard(context, 'Construction',
                      Icons.construction, const Color(0xFFFF9800))),
              const SizedBox(width: 8),
              Expanded(
                  child: _categoryCard(context, 'Cleaning',
                      Icons.cleaning_services, const Color(0xFF4CAF50))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                  child: _categoryCard(context, 'Delivery',
                      Icons.delivery_dining, const Color(0xFF2196F3))),
              const SizedBox(width: 8),
              Expanded(
                  child: _categoryCard(context, 'Tech', Icons.computer,
                      const Color(0xFF9C27B0))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _categoryCard(
      BuildContext context, String title, IconData icon, Color color) {
    return JobCategoryCard(
      icon: icon,
      title: title,
      jobCount: '',
      color: color,
      onTap: () => _navigateToCategory(context, title),
    );
  }

  Widget _buildUrgentJobsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Urgent Hiring',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : latestJobs.isEmpty
                  ? const Text("No jobs available")
                  : SizedBox(
                      height: 150,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: latestJobs.length,
                        itemBuilder: (context, index) {
                          final job = latestJobs[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: GestureDetector(
                              onTap: () => _navigateToDetails(job),
                              child: CompactJobCard(
                                jobTitle: job['title'] ?? '',
                                company: job['user']?['name'] ?? 'Company',
                                location: job['location'] ?? '',
                                salary: "${job['salary']}\$/hr",
                                timePosted: 'New',
                                isUrgent: true,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _buildRecommendedJobsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recommended For You',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          isLoading
              ? const SizedBox() // لا داعي لإظهار مؤشر تحميل مرتين
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: latestJobs.length,
                  itemBuilder: (context, index) {
                    final job = latestJobs[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => _navigateToDetails(job),
                        child: CompactJobListCard(
                          jobTitle: job['title'] ?? '',
                          company: job['user']?['name'] ?? 'Company',
                          location: job['location'] ?? '',
                          salary: "${job['salary']}\$/hr",
                          timePosted: 'Recent',
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  void _navigateToDetails(dynamic job) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => JobDetailsScreen(job: job)),
    );
  }

  void _navigateToCategory(BuildContext context, String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => CategoryJobsScreen(categoryName: category)),
    );
  }
}
