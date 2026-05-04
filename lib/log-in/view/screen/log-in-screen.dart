import 'package:flutter/material.dart';
import 'package:work_by_hour/log-in/view/widgets/log-in-form.dart';
import 'package:work_by_hour/log-in/view/widgets/log-in-header.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TIP: If you have an AuthProvider, you might want to clear errors here 
    // using: Provider.of<AuthProvider>(context, listen: false).clearError();

    return Scaffold(
      // CHANGED: Using extendBodyBehindAppBar for a cleaner look with your transparent AppBar
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 60.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              // Header with Logo
              const LoginHeader(),
              
              const SizedBox(height: 40),
              
              // Login Form
              const LoginForm(),
              
              const SizedBox(height: 30),
              
              // Don't have account
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Don\'t have an account? ',
                    style: TextStyle(color: Colors.grey, fontSize: 15),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to registration or pop back
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Sign Up',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}