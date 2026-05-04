import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_by_hour/log-in/data/login_data.dart';
import 'package:work_by_hour/log-in/data/login_response.dart';
import 'package:work_by_hour/services/api_service.dart';
import 'package:work_by_hour/services/auth_service.dart';
import 'package:work_by_hour/shared/utils/storage_service.dart';
import 'package:work_by_hour/sign-up/data/api_response.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Email/Phone Field
          TextFormField(
            controller: _emailController,
            decoration: InputDecoration(
              labelText: 'Email or Phone',
              hintText: 'Enter email or phone number',
              prefixIcon: const Icon(Icons.email_outlined),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) =>
                (value == null || value.isEmpty) ? 'Please enter email' : null,
          ),
          const SizedBox(height: 15),
          // Password Field
          TextFormField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_isPasswordVisible
                    ? Icons.visibility
                    : Icons.visibility_off),
                onPressed: () =>
                    setState(() => _isPasswordVisible = !_isPasswordVisible),
              ),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            validator: (value) {
              if (value == null || value.isEmpty)
                return 'Please enter password';
              if (value.length < 6) return 'Minimum 6 characters';
              return null;
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed:
                  _isLoading ? null : () {/* Implement forgot password */},
              child: const Text('Forgot Password?',
                  style: TextStyle(color: Colors.blue)),
            ),
          ),
          const SizedBox(height: 25),
          _buildLoginButton(),
          const SizedBox(height: 20),
          _buildDivider(),
          const SizedBox(height: 20),
          _buildSocialButtons(),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2575FC),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : const Text('Login',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ========== UPDATED LOGIN LOGIC ==========
  // ========== UPDATED LOGIN LOGIC (COMPLETED) ==========
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final loginData = LoginData(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // 1. استدعاء الـ API لتسجيل الدخول
      final ApiResponse<LoginResponse> response =
          await AuthService.login(loginData);

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (response.success && response.data != null) {
        _showSuccessSnackBar();

        // 2. استخراج البيانات
        final String token = response.data!.token;
        final String userType = response.data!.user.userType;
        final int userId = response.data!.user.id; // استخراج الـ ID كـ رقم

        // 3. الحفظ الدائم (StorageService + SharedPreferences)
        final storage = StorageService();
        await storage.saveToken(token);
        await storage.saveUserType(userType);

        // حفظ بيانات المستخدم في الـ StorageService (كخريطة)
        await storage.saveUserData({
          'id': userId,
          'name': response.data!.user.name,
          'email': response.data!.user.email,
        });

        // 🔥 التعديل الجوهري: حفظ الـ user_id بشكل منفصل لاستخدامه في الدردشة 🔥
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', userId);

        // 4. تهيئة ApiService
        final apiService = ApiService();
        await apiService.init();

        print('✅ Logged in as: $userType');
        print('✅ User ID saved for Chat: $userId');

        // 5. التوجيه للشاشة المناسبة
        _navigateBasedOnUserType(userType);
      } else {
        _handleLoginFailure(response);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _handleLoginError(e);
    }
  }

  void _navigateBasedOnUserType(String userType) {
    if (userType == 'employer') {
      Navigator.pushReplacementNamed(context, '/employerHome');
    } else if (userType == 'jobseeker' || userType == 'jobSeeker') {
      Navigator.pushReplacementNamed(context, '/jobSeekerHome');
    } else {
      // Fallback or default navigation
      _showErrorDialog('Unknown User Type',
          'User type "$userType" is not recognized. Defaulting to job seeker view.');
      Navigator.pushReplacementNamed(context, '/jobSeekerHome');
    }
  }

  void _handleLoginFailure(ApiResponse<LoginResponse> response) {
    String errorMessage = response.message.isNotEmpty
        ? response.message
        : 'Invalid email or password';

    // Check for validation errors from API
    if (response.errors != null && response.errors!.isNotEmpty) {
      final errorList = response.errors!.values.expand((e) => e).toList();
      if (errorList.isNotEmpty) {
        errorMessage = errorList.join('\n');
      }
    }

    _showErrorDialog('Login Failed', errorMessage);
  }

  void _handleLoginError(dynamic error) {
    String errorMessage = 'An unexpected error occurred';

    if (error is SocketException ||
        error.toString().contains('Connection failed')) {
      errorMessage = 'No internet connection. Please check your network.';
    } else if (error is TimeoutException) {
      errorMessage = 'Connection timeout. Please try again.';
    } else {
      errorMessage = 'Error: ${error.toString()}';
    }

    _showErrorDialog('Connection Error', errorMessage);
  }

  // ========== UI HELPERS ==========
  void _showSuccessSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Login Successful'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Row(children: [
      Expanded(child: Divider(color: Colors.grey[300])),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 15),
        child: Text('or continue with'),
      ),
      Expanded(child: Divider(color: Colors.grey[300])),
    ]);
  }

  Widget _buildSocialButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSocialIcon(Icons.g_mobiledata, Colors.red),
        const SizedBox(width: 20),
        _buildSocialIcon(Icons.facebook, Colors.blue),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
