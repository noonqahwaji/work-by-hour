// lib/services/notification_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static const String _baseUrl = 'http://your-laravel-app.com/api';
  static String? _token;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  static Future<List<dynamic>> getNotifications({
    int page = 1,
    bool unreadOnly = false,
  }) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/notifications?page=$page&unread=${unreadOnly ? 'true' : 'false'}'),
      headers: {'Authorization': 'Bearer $_token'},
    );
    
    return jsonDecode(response.body)['data'];
  }

  static Future<int> getUnreadCount() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/notifications/unread-count'),
      headers: {'Authorization': 'Bearer $_token'},
    );
    
    return jsonDecode(response.body)['data']['count'];
  }

  static Future<void> markAsRead(String notificationId) async {
    await http.put(
      Uri.parse('$_baseUrl/notifications/$notificationId/read'),
      headers: {'Authorization': 'Bearer $_token'},
    );
  }

  static Future<void> markAllAsRead() async {
    await http.post(
      Uri.parse('$_baseUrl/notifications/mark-all-read'),
      headers: {'Authorization': 'Bearer $_token'},
    );
  }

  static Future<Map<String, dynamic>> getPreferences() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/notifications/preferences'),
      headers: {'Authorization': 'Bearer $_token'},
    );
    
    return jsonDecode(response.body)['data'];
  }

  static Future<void> updatePreferences(Map<String, dynamic> preferences) async {
    await http.put(
      Uri.parse('$_baseUrl/notifications/preferences'),
      headers: {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'preferences': preferences}),
    );
  }
}