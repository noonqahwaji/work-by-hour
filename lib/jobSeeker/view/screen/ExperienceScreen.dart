import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ExperienceScreen extends StatefulWidget {
  const ExperienceScreen({super.key});

  @override
  State<ExperienceScreen> createState() => _ExperienceScreenState();
}

class _ExperienceScreenState extends State<ExperienceScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers لبيانات الفورم
  final _companyController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  List<dynamic> _experiences = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchExperiences();
  }

  // جلب الخبرات من السيرفر
  Future<void> _fetchExperiences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/seeker/experiences'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
      ).timeout(
          const Duration(seconds: 10)); // إضافة مهلة زمنية لكي لا يعلق للأبد

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _experiences = data['data'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);

      // إظهار تنبيه للمستخدم بالخطأ
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Connection Error: $e")));
    }
  }

  // إرسال خبرة جديدة للسيرفر
  Future<void> _addExperience() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/seeker/experiences'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'company_name': _companyController.text,
          'job_title': _titleController.text,
          'start_date': _startDateController.text,
          'end_date': _endDateController.text,
          'description': _descriptionController.text,
        }),
      );

      if (response.statusCode == 200) {
        _companyController.clear();
        _titleController.clear();
        _startDateController.clear();
        _endDateController.clear();
        _descriptionController.clear();
        _fetchExperiences(); // تحديث القائمة
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Experience Added!")));
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Experiences',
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
                  // --- قسم عرض الخبرات الحالية ---
                  const Text("My History",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  _experiences.isEmpty
                      ? const Text("No experiences added yet.",
                          style: TextStyle(color: Colors.grey))
                      : Column(
                          children: _experiences
                              .map((exp) => _buildExperienceItem(exp))
                              .toList(),
                        ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Divider(thickness: 1.5),
                  ),

                  // --- قسم فورم الإضافة ---
                  const Text("Add New Experience",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  _buildAddForm(),
                ],
              ),
            ),
    );
  }

  Widget _buildExperienceItem(dynamic exp) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF), // الأزرق الفاتح الذي اتفقنا عليه
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.business_center,
                    color: Color(0xFF0D47A1), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exp['job_title'] ?? 'No Title',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                        ),
                      ),
                      Text(
                        exp['company_name'] ?? 'Company Name',
                        style: TextStyle(fontSize: 14, color: Colors.blue[800]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // سطر التاريخ والموقع
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  "${exp['start_date']} - ${exp['is_current'] == 1 ? 'Present' : exp['end_date'] ?? ''}",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                if (exp['location'] != null) ...[
                  const SizedBox(width: 15),
                  const Icon(Icons.location_on_outlined,
                      size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(exp['location'],
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ]
              ],
            ),

            // --- عرض التفاصيل هنا تحت التاريخ ---
            if (exp['description'] != null &&
                exp['description'].toString().isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(color: Colors.white, thickness: 1), // فاصل بسيط
              ),
              const Text(
                "Responsibilities:",
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54),
              ),
              const SizedBox(height: 4),
              Text(
                exp['description'],
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                  height: 1.5, // لزيادة تباعد الأسطر لراحة العين
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAddForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _buildTextField(_titleController,
              "Job Title (e.g. Flutter Developer)", Icons.work),
          _buildTextField(
              _companyController, "Company Name", Icons.location_city),
          Row(
            children: [
              Expanded(
                  child: _buildTextField(_startDateController,
                      "Start Date (YYYY-MM-DD)", Icons.date_range)),
              const SizedBox(width: 10),
              Expanded(
                  child: _buildTextField(
                      _endDateController, "End Date", Icons.date_range)),
            ],
          ),
          _buildTextField(_descriptionController, "Description (Optional)",
              Icons.description,
              maxLines: 3),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _addExperience,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Save Experience",
                      style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 50), // مساحة إضافية للسكرول
        ],
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        validator: (value) =>
            value!.isEmpty && label != "Description (Optional)"
                ? "Field required"
                : null,
      ),
    );
  }
}
