import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EmployerAnalyticsScreen extends StatefulWidget {
  const EmployerAnalyticsScreen({super.key});

  @override
  State<EmployerAnalyticsScreen> createState() =>
      _EmployerAnalyticsScreenState();
}

class _EmployerAnalyticsScreenState extends State<EmployerAnalyticsScreen> {
  bool isLoading = true;
  Map<String, dynamic> stats = {
    'total_jobs': '0',
    'active_jobs': '0',
    'total_applicants': '0',
    'active_chats': '0',
  };

  @override
  void initState() {
    super.initState();
    _fetchRealStats();
  }

  Future<void> _fetchRealStats() async {
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/employer/stats-summary'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        setState(() {
          stats = jsonResponse['data'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFF),
        appBar: AppBar(
          title: const Text('Analytics Dashboard',
              style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          backgroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
            tabs: [
              Tab(text: "Statistics", icon: Icon(Icons.analytics_outlined)),
              Tab(text: "Performance", icon: Icon(Icons.speed_outlined)),
            ],
          ),
          actions: [
            IconButton(
                icon: const Icon(Icons.refresh, color: Colors.blue),
                onPressed: _fetchRealStats),
          ],
        ),
        body: TabBarView(
          children: [
            _buildStatsTab(),
            _buildPerformanceTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsTab() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text("Hiring Summary",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.3,
          children: [
            _buildStatCard('Total Jobs', stats['total_jobs'].toString(),
                Icons.work, Colors.blue),
            _buildStatCard('Active Jobs', stats['active_jobs'].toString(),
                Icons.bolt, Colors.orange),
            _buildStatCard('Applicants', stats['total_applicants'].toString(),
                Icons.people, Colors.green),
            _buildStatCard('Hired/Active', stats['active_chats'].toString(),
                Icons.check_circle, Colors.purple),
          ],
        ),
        const SizedBox(height: 30),
        _buildSimpleTipCard(
            "Tip: Jobs with specific salaries attract 30% more applicants."),
      ],
    );
  }

  Widget _buildPerformanceTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text("Account & Performance",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        _buildRatingCard(),
        const SizedBox(height: 20),
        _buildPerformanceItem("Response Time", "2 Hours", 0.85, Colors.green),
        _buildPerformanceItem(
            "Job Description Quality", "Excellent", 0.95, Colors.blue),
        _buildPerformanceItem("Profile Completion", "75%", 0.75, Colors.orange),
        const SizedBox(height: 30),
        const Text("Monthly Growth (Estimated)",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _buildFakeGrowthChart(),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Text(value,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildRatingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          const Text("Company Rating",
              style: TextStyle(fontSize: 15, color: Colors.grey)),
          const SizedBox(height: 10),
          const Text("4.8",
              style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.black)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
                5,
                (index) => Icon(Icons.star,
                    color: index < 4 ? Colors.amber : Colors.grey.shade300)),
          ),
          const SizedBox(height: 5),
          const Text("Based on 150 applicants",
              style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildPerformanceItem(
      String title, String value, double progress, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(value,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.1),
              color: color,
              minHeight: 8),
        ],
      ),
    );
  }

  Widget _buildFakeGrowthChart() {
    return Container(
      height: 100,
      decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15)),
      child: const Center(
        child: Text("📈 Chart visualization coming soon",
            style: TextStyle(color: Colors.blueGrey, fontSize: 13)),
      ),
    );
  }

  Widget _buildSimpleTipCard(String tip) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF2575FC), Color(0xFF6A11CB)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb, color: Colors.white, size: 30),
          const SizedBox(width: 15),
          Expanded(
              child: Text(tip,
                  style: const TextStyle(color: Colors.white, fontSize: 14))),
        ],
      ),
    );
  }
}
