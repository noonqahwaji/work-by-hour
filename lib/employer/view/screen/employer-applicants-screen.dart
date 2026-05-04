import 'package:flutter/material.dart';
import 'package:work_by_hour/services/api_service.dart';
import '../../widget/applicant-card.dart';
// لا تنسى استيراد صفحة البروفايل هنا
import 'ApplicantProfileScreen.dart';

class EmployerApplicantsScreen extends StatefulWidget {
  const EmployerApplicantsScreen({super.key});

  @override
  State<EmployerApplicantsScreen> createState() =>
      _EmployerApplicantsScreenState();
}

class _EmployerApplicantsScreenState extends State<EmployerApplicantsScreen> {
  int _selectedTab = 0;
  String _searchQuery = "";
  final ApiService _apiService = ApiService();

  String? _getStatusFromTab(int index) {
    switch (index) {
      case 1:
        return 'pending';
      case 2:
        return 'interview';
      case 3:
        return 'hired';
      case 4:
        return 'rejected';
      default:
        return null;
    }
  }

  Future<void> _updateStatus(int applicantId, String newStatus) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final response = await _apiService.put(
        '/employer/applicants/$applicantId/status',
        data: {'status': newStatus},
      );

      if (!mounted) return;
      Navigator.pop(context);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Status updated successfully!'),
              backgroundColor: Colors.green),
        );
        setState(() {}); // لتحديث القائمة بعد تغيير الحالة
      }
    } catch (e) {
      if (!mounted) return;
      if (Navigator.canPop(context)) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // دالة مخصصة للانتقال لصفحة البروفايل لتجنب تكرار الكود
  void _navigateToProfile(dynamic applicant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ApplicantProfileScreen(applicant: applicant),
      ),
    );
  }

  void _showActionBottomSheet(BuildContext context, dynamic applicant) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Action for: ${applicant['user']['name']}",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _buildActionOption(
                icon: Icons.hourglass_empty,
                color: Colors.orange,
                label: "Set as Pending",
                onTap: () {
                  Navigator.pop(context);
                  _updateStatus(applicant['id'], 'pending');
                },
              ),
              _buildActionOption(
                icon: Icons.video_call_outlined,
                color: Colors.purple,
                label: "Schedule/Set Interview",
                onTap: () {
                  Navigator.pop(context);
                  _updateStatus(applicant['id'], 'interview');
                },
              ),
              _buildActionOption(
                icon: Icons.check_circle_outline,
                color: Colors.green,
                label: "Hire Applicant",
                onTap: () {
                  Navigator.pop(context);
                  _updateStatus(applicant['id'], 'hired');
                },
              ),
              _buildActionOption(
                icon: Icons.highlight_off,
                color: Colors.red,
                label: "Reject Applicant",
                onTap: () {
                  Navigator.pop(context);
                  _updateStatus(applicant['id'], 'rejected');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionOption(
      {required IconData icon,
      required Color color,
      required String label,
      required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Job Applicants'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search by name...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildTabItem('All', 0),
                _buildTabItem('Pending', 1),
                _buildTabItem('Interview', 2),
                _buildTabItem('Hired', 3),
                _buildTabItem('Rejected', 4),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              // هنا نمرر الـ key لضمان إعادة بناء الـ FutureBuilder عند تحديث الحالة
              key: ValueKey('$_selectedTab-$_searchQuery'),
              future: _apiService.getApplicants(
                status: _getStatusFromTab(_selectedTab),
                search: _searchQuery.isEmpty ? null : _searchQuery,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                final List applicants = snapshot.data?['data']['data'] ?? [];
                if (applicants.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: applicants.length,
                  itemBuilder: (context, index) {
                    final applicant = applicants[index];
                    return ApplicantCard(
                      applicantData: applicant,
                      // هذا الـ onTap سيجعل البطاقة بالكامل قابلة للضغط
                      onActionPressed: () {
                        _showActionBottomSheet(context, applicant);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(String label, int index) {
    bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2575FC) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.person_search, size: 80, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        const Text("No applicants found",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
