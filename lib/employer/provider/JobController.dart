import 'package:flutter/material.dart';
import 'package:work_by_hour/services/api_service.dart';

class JobController {
  final ApiService _apiService = ApiService();

  // تعريف الـ Controllers
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final locationController = TextEditingController();
  final salaryController = TextEditingController();
  final requirementsController = TextEditingController();
  final benefitsController = TextEditingController();

  // القيم المختارة من الـ Dropdowns
  String selectedJobType = 'Tech';
  String selectedExpLevel = 'entry';

  // تنظيف الذاكرة
  void dispose() {
    titleController.dispose();
    descController.dispose();
    locationController.dispose();
    salaryController.dispose();
    requirementsController.dispose();
    benefitsController.dispose();
  }

  // دالة الإرسال
  Future<bool> submitJob() async {
    final Map<String, dynamic> jobData = {
      'title': titleController.text,
      'description': descController.text,
      'job_type': selectedJobType,
      'location': locationController.text,
      'salary': double.tryParse(salaryController.text) ?? 0.0,
      'experience_level': selectedExpLevel,
      'requirements': requirementsController.text
          .split('\n')
          .where((s) => s.isNotEmpty)
          .toList(),
      'benefits': benefitsController.text
          .split('\n')
          .where((s) => s.isNotEmpty)
          .toList(),
    };

    return await _apiService.postJob(jobData);
  }
}
