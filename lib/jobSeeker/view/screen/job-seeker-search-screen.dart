import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:work_by_hour/jobSeeker/view/screen/job_details_screen.dart';
import '../../widget/job-seeker-job-card.dart'; // للوصول لـ CompactJobListCard

class JobSeekerSearchScreen extends StatefulWidget {
  const JobSeekerSearchScreen({super.key});

  @override
  State<JobSeekerSearchScreen> createState() => _JobSeekerSearchScreenState();
}

class _JobSeekerSearchScreenState extends State<JobSeekerSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isLoading = false;

  // دالة البحث
  Future<void> _searchJobs() async {
    if (_searchController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.get(
        Uri.parse(
            'http://10.0.2.2:8000/api/seeker/search?query=${_searchController.text}'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          // نتحقق من وجود المفتاح data لنتفادى كراش التطبيق
          _searchResults = data['data'] ?? [];
        });
      } else {
        print("Server Error: ${response.body}");
      }
    } catch (e) {
      debugPrint("Search error: $e");
    } finally {
      // هذا السطر "finally" يضمن توقف التحميل سواء نجح الطلب أو فشل
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Find Your Opportunity',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // بار البحث الأنيق
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search by job title...',
                        prefixIcon: Icon(Icons.search, color: Colors.blue),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 15),
                      ),
                      onSubmitted: (_) =>
                          _searchJobs(), // البحث عند ضغط Enter في الكيبورد
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // زر البحث
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.search, color: Colors.white),
                    onPressed: _searchJobs,
                  ),
                ),
              ],
            ),
          ),

          // النتائج
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final job = _searchResults[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          JobDetailsScreen(job: job)),
                                );
                              },
                              child: CompactJobListCard(
                                jobTitle: job['title'] ?? '',
                                company: job['user']?['name'] ?? 'Company',
                                location: job['location'] ?? '',
                                salary: "${job['salary']}\$/hr",
                                timePosted: 'Found',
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isEmpty
                ? 'Type something to search'
                : 'No jobs found matching your search',
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }
}
