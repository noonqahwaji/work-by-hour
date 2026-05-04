import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_by_hour/log-in/data/login_data.dart';
import 'package:work_by_hour/log-in/data/login_response.dart';
import 'package:work_by_hour/sign-up/data/api_response.dart';
import 'package:work_by_hour/sign-up/data/sign-up-data.dart';

class AuthService {
  // ========== CRITICAL CHANGE HERE ==========
  // Change from localhost:8080 to Android emulator URL
  // static const String _baseUrl = 'http://10.0.2.2:8000/api'; // Android emulator

  // For iOS simulator, use:
  static const String _baseUrl = 'http://10.0.2.2:8000/api';

  // For physical device, use your computer's IP:
  // static const String _baseUrl = 'http://192.168.1.100:8000/api';

  static const Duration _timeoutDuration = Duration(seconds: 30);

  // Store token
  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static String? getToken() {
    return _token;
  }

  static void clearToken() {
    _token = null;
  }

  // ========== EXISTING SIGNUP METHOD (IMPLEMENTED) ==========
  static Future<ApiResponse<SignUpResponse>> signUp(
      SignUpData signUpData) async {
    print(
        '🚀 [${DateTime.now()}] signUp called with data: ${signUpData.toJson()}');

    try {
      final url = Uri.parse('$_baseUrl/register');
      print('📡 Making POST request to: $url');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(signUpData.toJson()),
          )
          .timeout(_timeoutDuration);

      print('📥 Response status code: ${response.statusCode}');
      print('📥 Response headers: ${response.headers}');
      print('📥 Raw response body: ${response.body}');

      final responseData = jsonDecode(response.body);
      print('📋 Parsed response data: $responseData');

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseData['success'] == true) {
          _token = responseData['data']['token'] ?? responseData['token'];
          print(
              '✅ Registration successful! Token saved: ${_token != null ? "Yes" : "No"}');

          return ApiResponse<SignUpResponse>(
            success: true,
            message: responseData['message'] ?? 'Registration successful',
            data: SignUpResponse.fromJson(responseData['data']),
          );
        } else {
          print('❌ Registration failed - API returned success: false');
          print('❌ Error message: ${responseData['message']}');
          print('❌ Errors: ${responseData['errors']}');

          return ApiResponse<SignUpResponse>(
            success: false,
            message: responseData['message'] ?? 'Registration failed',
            errors: responseData['errors'],
          );
        }
      } else {
        print('❌ HTTP Error: Status code ${response.statusCode}');

        return ApiResponse<SignUpResponse>(
          success: false,
          message:
              'Registration failed with status code: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      print('⏰ TimeoutException: Request timed out after $_timeoutDuration');

      return ApiResponse<SignUpResponse>(
        success: false,
        message: 'Connection timeout. Please try again.',
      );
    } catch (e, stackTrace) {
      print('💥 Exception caught: $e');
      print('📝 Stack trace: $stackTrace');

      return ApiResponse<SignUpResponse>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // ========== UPDATED LOGIN METHOD ==========
  static Future<ApiResponse<LoginResponse>> login(LoginData loginData) async {
    try {
      final url = Uri.parse('$_baseUrl/login');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(loginData.toJson()),
          )
          .timeout(_timeoutDuration);

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (responseData['success'] == true) {
          final data = responseData['data'];

          _token = data['token'];

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', _token!);

          return ApiResponse<LoginResponse>(
            success: true,
            message: responseData['message'] ?? 'Login successful',
            data: LoginResponse.fromJson(data),
          );
        } else {
          return ApiResponse<LoginResponse>(
            success: false,
            message: responseData['message'] ?? 'Login failed',
            errors: responseData['errors'],
          );
        }
      } else {
        return ApiResponse<LoginResponse>(
          success: false,
          message: 'Login failed with status code: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      return ApiResponse<LoginResponse>(
        success: false,
        message: 'Connection timeout. Please try again.',
      );
    } catch (e) {
      return ApiResponse<LoginResponse>(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // ========== UPDATED FORGOT PASSWORD METHOD ==========
  static Future<Map<String, dynamic>> forgotPassword(
      String emailOrPhone) async {
    try {
      final url = Uri.parse('$_baseUrl/forgot-password');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'email': emailOrPhone,
            }),
          )
          .timeout(_timeoutDuration);

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': responseData['success'] ?? true,
          'message': responseData['message'] ?? 'Password reset link sent',
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to send reset link',
          'errors': responseData['errors'],
        };
      }
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Connection timeout. Please try again.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // ========== ADD LOGOUT METHOD ==========
  static Future<Map<String, dynamic>> logout() async {
    try {
      if (_token == null) {
        return {
          'success': true,
          'message': 'Already logged out',
        };
      }

      final url = Uri.parse('$_baseUrl/logout');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      ).timeout(_timeoutDuration);

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      // Clear token regardless of response
      _token = null;

      return {
        'success': responseData['success'] ?? true,
        'message': responseData['message'] ?? 'Logged out successfully',
      };
    } catch (e) {
      // Still clear token even if request fails
      _token = null;
      return {
        'success': false,
        'message': 'Logout error: ${e.toString()}',
      };
    }
  }

  // ========== ADD CHECK AUTH STATUS METHOD ==========
  static Future<Map<String, dynamic>> checkAuthStatus() async {
    if (_token == null) {
      return {
        'success': false,
        'message': 'No token found',
        'isAuthenticated': false,
      };
    }

    try {
      final url = Uri.parse('$_baseUrl/user');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      ).timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'User is authenticated',
          'isAuthenticated': true,
          'data': jsonDecode(response.body),
        };
      } else {
        // Token is invalid
        _token = null;
        return {
          'success': false,
          'message': 'Session expired',
          'isAuthenticated': false,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Auth check failed',
        'isAuthenticated': false,
      };
    }
  }

  // ========== KEEP EXISTING HELPER METHODS ==========
  // Helper method to handle validation errors
  static String? getValidationErrorMessage(
    Map<String, dynamic>? errors,
    String fieldName,
  ) {
    if (errors != null && errors.containsKey(fieldName)) {
      final errorField = errors[fieldName];
      if (errorField is List && errorField.isNotEmpty) {
        return errorField.first.toString();
      }
      return errorField.toString();
    }
    return null;
  }

  // Helper to get formatted error message
  static String formatErrorMessage(Map<String, dynamic> response) {
    String message = response['message'] ?? 'An error occurred';

    if (response.containsKey('errors')) {
      final errors = response['errors'];
      if (errors is Map<String, dynamic>) {
        final errorList =
            errors.entries.map((e) => '${e.key}: ${e.value}').join('\n');
        message += '\n\n$errorList';
      }
    }

    return message;
  }
}
