import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_by_hour/jobSeeker/view/screen/ExperienceScreen.dart';
import 'package:work_by_hour/jobSeeker/view/screen/SkillScreen.dart';

class JobSeekerProfileScreen extends StatefulWidget {
  const JobSeekerProfileScreen({super.key});

  @override
  State<JobSeekerProfileScreen> createState() => _JobSeekerProfileScreenState();
}

class _JobSeekerProfileScreenState extends State<JobSeekerProfileScreen> {
  // متغيرات لحفظ بيانات المستخدم
  String firstName = "Loading...";
  String lastName = "";
  String email = "Loading...";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  // دالة جلب بيانات المستخدم من السيرفر
  Future<void> _fetchUserData() async {
    print("🚀 [Profile] Start fetching user data...");
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      print("🔑 [Profile] Token: ${token?.substring(0, 10)}...");

      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/user'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print("📊 [Profile] Status Code: ${response.statusCode}");
      print("📄 [Profile] Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final userData = responseData['data']; // الدخول لـ Key الخاص بـ data

        setState(() {
          firstName = userData['full_name'] ?? "No Name";
          lastName = userData['name'] ?? "";
          email = userData['email'] ?? "No Email";
          isLoading = false;
        });
      } else {
        print("⚠️ [Profile] Server returned error: ${response.statusCode}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("🚨 [Profile] Critical Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator()) // عرض مؤشر تحميل
          : ListView(
              children: [
                // Profile Header
                Container(
                  color: Colors.blue.shade50,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.blue.shade100,
                        child: const Icon(Icons.person,
                            size: 60, color: Colors.blue),
                      ),
                      const SizedBox(height: 16),
                      // عرض الاسم الكامل (الاسم الأول + الكنية)
                      Text(
                        '$firstName $lastName',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // عرض الإيميل الحقيقي
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                // باقي العناصر (Menu Items) تبقى كما هي...
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildSectionTitle('Account'),
                      _buildMenuItem(
                          Icons.person_outline, 'Personal Information', () {}),
                      _buildMenuItem(Icons.work_outline, 'Work Experience', () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const ExperienceScreen()));
                      }),
                      _buildMenuItem(
                          Icons.star_outline, 'Skills & Certifications', () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SkillScreen()));
                      }),
                      _buildSectionTitle('Support'),
                      _buildMenuItem(
                          Icons.help_outline, 'Help & Support', () {}),
                      _buildMenuItem(Icons.description_outlined,
                          'Terms & Conditions', () {}),
                      _buildSectionTitle('Account Actions'),
                      _buildMenuItem(
                        Icons.logout_outlined,
                        'Logout',
                        () {
                          // هنا يمكنك إضافة منطق تسجيل الخروج ومسح التوكن
                        },
                        color: Colors.red.shade600,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // توابع الـ Builder تبقى كما هي بدون تغيير...
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Text(title,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87)),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap,
      {Color? color}) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: (color ?? Colors.blue).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color ?? Colors.blue),
      ),
      title: Text(title, style: TextStyle(color: color ?? Colors.black87)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
      onTap: onTap,
    );
  }
}
