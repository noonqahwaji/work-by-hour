import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as dio;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_by_hour/employer/data/employer_overview.dart';
import 'package:work_by_hour/employer/data/recent_activity.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  bool _initialized = false;

  // تحديد الرابط الأساسي بناءً على المنصة
  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:8000/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:8000/api';
    return 'http://localhost:8000/api';
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // تهيئة المكتبة وإضافة الـ Interceptors
  Future<void> init() async {
    if (_initialized) return;

    final token = await _getToken();

    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ),
    );

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final currentToken = await _getToken();
        if (currentToken != null) {
          options.headers['Authorization'] = 'Bearer $currentToken';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (kDebugMode) print('❌ [API Error] ${error.response?.data}');
        return handler.next(error);
      },
    ));

    _initialized = true;
  }

  // --- دالة نشر الوظيفة (المعدلة والمختصرة باستخدام Dio) ---
  Future<bool> postJob(Map<String, dynamic> jobData) async {
    try {
      await init(); // ضمان التهيئة وجلب التوكن تلقائياً
      final response = await _dio.post('/employer/jobs', data: jobData);

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- دوال لوحة التحكم (Dashboard) ---
  Future<EmployerOverview> getEmployerOverview() async {
    try {
      await init();
      final response = await _dio.get('/employer/dashboard/overview');
      if (response.statusCode == 200) {
        return EmployerOverview.fromJson(response.data);
      }
      throw Exception('Failed to load overview');
    } catch (e) {
      return EmployerOverview(
          activeJobs: 0, applicants: 0, interviews: 0, hired: 0);
    }
  }

  Future<List<RecentActivityItem>> getRecentActivity() async {
    try {
      await init();
      final response = await _dio.get('/employer/dashboard/recent-activity');
      if (response.statusCode == 200) {
        final list = response.data['data'] as List<dynamic>;
        return list.map((e) => RecentActivityItem.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // لإدارة الحساب
  void updateHeaders(String token) =>
      _dio.options.headers['Authorization'] = 'Bearer $token';

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    if (_initialized) _dio.options.headers.remove('Authorization');
  }

  // --- دالة جلب وظائف صاحب العمل (مع الفلترة والبحث) ---
  Future<dynamic> getEmployerJobs({String? status, String? search}) async {
    try {
      await init(); // ضمان التهيئة

      final response = await _dio.get(
        '/employer/jobs',
        queryParameters: {
          'status': status,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );

      if (response.statusCode == 200) {
        // نرجعه كـ Map لأن لارافيل يرسل بيانات الـ Pagination (current_page, last_page, data)
        return response.data;
      }
      return {
        'data': {'data': []}
      }; // إرجاع هيكل فارغ في حال الفشل
    } catch (e) {
      if (kDebugMode) print('❌ [GetJobs Error] $e');
      return {
        'data': {'data': []}
      };
    }
  }

  // في ملف api_service.dart سنحتاج شيئاً يشبه هذا:
  Future<dynamic> getJobDetails(String jobId) async {
    try {
      await init(); // ضمان التهيئة وجلب التوكن
      final response = await _dio.get('/employer/jobs/$jobId');

      if (response.statusCode == 200) {
        return response
            .data['data']; // لارافيل عادة يضع البيانات داخل مفتاح data
      }
      throw Exception('Failed to load job details');
    } catch (e) {
      if (kDebugMode) print('❌ [GetJobDetails Error] $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getApplicants(
      {String? status, String? search, int page = 1}) async {
    try {
      // بناء الرابط مع المعاملات
      String url = '/employer/applicants?page=$page';
      if (status != null && status != 'all') url += '&status=$status';
      if (search != null) url += '&search=$search';

      final Response response = await _dio.get(url);
      return response.data;
    } catch (e) {
      throw Exception("Failed to load applicants: $e");
    }
  }

  // أضف هذه الدالة داخل كلاس ApiService
  Future<dynamic> put(String endpoint, {Map<String, dynamic>? data}) async {
    try {
      // ملاحظة: تأكد من استخدام نفس المكتبة التي تستخدمها (Dio أو Http)
      // سأفترض هنا أنك تستخدم Dio بناءً على المشاريع السابقة
      final response = await _dio.put(
        endpoint,
        data: data,
      );
      return response;
    } catch (e) {
      print("ApiService PUT Error: $e");
      rethrow;
    }
  }

  // --- دالة حذف الوظيفة ---
  Future<void> deleteJob(String id) async {
    try {
      await init(); // ضمان التهيئة
      await _dio.delete('/employer/jobs/$id');
    } catch (e) {
      if (kDebugMode) print('❌ [Delete Error] $e');
      rethrow;
    }
  }

  // --- دالة تحديث الحالة ---
  Future<void> updateJobStatus(String id, String status) async {
    try {
      await init(); // ضمان التهيئة
      await _dio.put('/employer/jobs/$id', data: {'status': status});
    } catch (e) {
      if (kDebugMode) print('❌ [UpdateStatus Error] $e');
      rethrow;
    }
  }
}
