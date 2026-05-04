import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:work_by_hour/employer/provider/employer_provider.dart';
import 'package:work_by_hour/employer/view/employer-main-screen.dart';
import 'package:work_by_hour/home/view/screen/home-screen.dart';
import 'package:work_by_hour/jobSeeker/view/screen/job-seeker-main-screen.dart';
import 'package:work_by_hour/jobSeeker/view/screen/job-seeker-search-screen.dart';
import 'package:work_by_hour/jobSeeker/view/screen/job-seeker-applications-screen.dart';
import 'package:work_by_hour/jobSeeker/view/screen/job-seeker-messages-screen.dart';
import 'package:work_by_hour/jobSeeker/view/screen/job-seeker-profile-screen.dart';
import 'package:work_by_hour/log-in/view/screen/log-in-screen.dart';
import 'package:work_by_hour/roleSelection/view/screen/role-selection-screen.dart';
import 'package:work_by_hour/sign-up/view/screen/sign-up-screen.dart';
import 'getStarted/view/screen/get-started-screen.dart';
import 'package:work_by_hour/services/auth_service.dart'; // ADD THIS
import 'package:work_by_hour/shared/utils/storage_service.dart'; // ADD THIS

void main() async {
  // ========== CRITICAL: ADD THESE 3 LINES ==========
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeApp(); // Initialize token before app starts
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EmployerProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

// ========== NEW FUNCTION: Initialize token on app start ==========
Future<void> _initializeApp() async {
  try {
    print('🚀 Initializing app...');

    // Initialize storage and restore token
    final storage = StorageService();
    final token = await storage.getToken();

    if (token != null && token.isNotEmpty) {
      // Restore token to AuthService
      AuthService.setToken(token);
    } else {}
  } catch (e) {}
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SA\'I - ساعي',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // KEEP ALL ROUTES - THIS IS WHAT MAKES NAVIGATION WORK
      routes: {
        '/': (context) => const AuthWrapper(), // Updated
        '/getStarted': (context) => const GetStartedScreen(),
        '/signUp': (context) => const SignUpScreen(),
        '/login': (context) => const LoginScreen(),
        '/roleSelection': (context) => const RoleSelectionScreen(),
        '/jobSeekerHome': (context) => const JobSeekerMainScreen(),
        '/jobSeekerSearch': (context) => const JobSeekerSearchScreen(),
        '/jobSeekerApplications': (context) =>
            const JobSeekerApplicationsScreen(),
        '/jobSeekerMessages': (context) => const JobSeekerMessagesScreen(),
        '/jobSeekerProfile': (context) => const JobSeekerProfileScreen(),
        '/employerHome': (context) => const EmployerMainScreen(),
        '/home': (context) => const HomeScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

// ========== NEW WIDGET: Check authentication status ==========
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isAuthenticated = false;
  String? _userType;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final storage = StorageService();
    final token = await storage.getToken();
    final userType = await storage.getUserType(); // قراءة النوع المخزن

    if (token == null || token.isEmpty) {
      setState(() {
        _isAuthenticated = false;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isAuthenticated = true;
      _userType = userType; // تخزين النوع في الـ State
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const SplashScreen();

    if (_isAuthenticated) {
      // التوجيه الذكي
      if (_userType == 'employer') {
        return const EmployerMainScreen();
      } else {
        return const JobSeekerMainScreen(); // الواجهة الافتراضية للباحث
      }
    } else {
      return const GetStartedScreen();
    }
  }
}

// ========== SIMPLE SPLASH SCREEN ==========
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2575FC),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Arabic Text
            const Text(
              'ساعي',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 10),

            // SA'I logo
            Text(
              "SA'I",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Hourly Jobs Made Easy',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.8),
              ),
            ),

            const SizedBox(height: 30),

            const CircularProgressIndicator(
              color: Colors.white,
            ),

            const SizedBox(height: 20),

            Text(
              'Loading...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
