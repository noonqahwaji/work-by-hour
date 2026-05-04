import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SkillScreen extends StatefulWidget {
  const SkillScreen({super.key});

  @override
  State<SkillScreen> createState() => _SkillScreenState();
}

class _SkillScreenState extends State<SkillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<dynamic> _skills = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchSkills();
  }

  // 1. جلب المهارات من السيرفر
  Future<void> _fetchSkills() async {
    print("🚀 [Skills] Start fetching...");
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      // رادار التوكن
      if (token == null) {
        print("❌ [Skills] Error: No token found in SharedPreferences!");
      } else {
        print("🔑 [Skills] Token found: ${token.substring(0, 10)}...");
      }

      print(
          "🌐 [Skills] Sending request to: http://10.0.2.2:8000/api/seeker/skills");

      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/seeker/skills'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
      ).timeout(const Duration(seconds: 10)); // إضافة مهلة لكي لا يعلق التطبيق

      // رادار الرد
      print("📊 [Skills] Response Status Code: ${response.statusCode}");
      print("📄 [Skills] Full Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final decodedData = json.decode(response.body);

        // رادار البيانات
        if (decodedData['data'] != null) {
          print(
              "✅ [Skills] Data received. Count: ${decodedData['data'].length}");
          setState(() {
            _skills = decodedData['data'];
            _isLoading = false;
          });
        } else {
          print("⚠️ [Skills] Warning: 'data' key is null or missing!");
          setState(() => _isLoading = false);
        }
      } else if (response.statusCode == 401) {
        print("🚫 [Skills] Error: Unauthorized! Token might be expired.");
        setState(() => _isLoading = false);
      } else {
        print("🔥 [Skills] Server Error: ${response.statusCode}");
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print("🚨 [Skills] CRITICAL EXCEPTION: $e");
      setState(() => _isLoading = false);

      // إظهار تنبيه في الواجهة للمساعدة في الفحص
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Fetch Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // 2. إضافة مهارة جديدة
  Future<void> _addSkill() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/seeker/skills'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': _nameController.text,
          'description': _descriptionController.text,
        }),
      );

      if (response.statusCode == 200) {
        _nameController.clear();
        _descriptionController.clear();
        _fetchSkills(); // تحديث القائمة فوراً
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Skill added successfully!"),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint("Error adding skill: $e");
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Skills & Certifications',
            style: TextStyle(
                color: Color(0xFF0D47A1), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0D47A1)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- قائمة المهارات الحالية ---
                  const Text("My Skills",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E))),
                  const SizedBox(height: 15),
                  _skills.isEmpty
                      ? _buildEmptyState()
                      : Column(
                          children: _skills
                              .map((skill) => _buildSkillCard(skill))
                              .toList(),
                        ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 25),
                    child: Divider(thickness: 1, color: Color(0xFFE3F2FD)),
                  ),

                  // --- فورم إضافة مهارة ---
                  const Text("Add New Skill",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E))),
                  const SizedBox(height: 15),
                  _buildAddForm(),
                ],
              ),
            ),
    );
  }

  Widget _buildSkillCard(dynamic skill) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: const CircleAvatar(
          backgroundColor: Colors.blue,
          child: Icon(Icons.star_rounded, color: Colors.white, size: 20),
        ),
        title: Text(
          skill['name'] ?? '',
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Color(0xFF0D47A1)),
        ),
        subtitle: skill['description'] != null &&
                skill['description'].toString().isNotEmpty
            ? Text(skill['description'],
                style: TextStyle(color: Colors.grey[700], fontSize: 13))
            : null,
      ),
    );
  }

  Widget _buildAddForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: "Skill Name (e.g. Flutter, SQL)",
              prefixIcon: const Icon(Icons.psychology, color: Colors.blue),
              filled: true,
              fillColor: const Color(0xFFF8FBFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
            validator: (value) =>
                value!.isEmpty ? "Please enter skill name" : null,
          ),
          const SizedBox(height: 15),
          TextFormField(
            controller: _descriptionController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: "Short Description (Optional)",
              prefixIcon: const Icon(Icons.notes, color: Colors.blue),
              filled: true,
              fillColor: const Color(0xFFF8FBFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _addSkill,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 2,
              ),
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Save Skill",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        children: [
          Icon(Icons.lightbulb_outline, size: 40, color: Colors.grey),
          SizedBox(height: 10),
          Text("No skills highlighted yet.",
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
