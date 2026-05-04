import 'package:flutter/material.dart';
import 'package:work_by_hour/employer/view/screen/employer_job_details_screen.dart';
import 'package:work_by_hour/services/api_service.dart';

// --- Models ---

class JobTab {
  final String id;
  final String label;

  const JobTab({
    required this.id,
    required this.label,
  });
}

class Job {
  final String id;
  final String title;
  final String location;
  final String salary;
  final String posted;
  final int applicants;
  final String status;
  final String type;

  const Job({
    required this.id,
    required this.title,
    required this.location,
    required this.salary,
    required this.posted,
    required this.applicants,
    required this.status,
    required this.type,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      location: json['location'] ?? '',
      salary: json['salary']?.toString() ?? 'N/A',
      posted: json['created_at'] != null
          ? json['created_at'].toString().split('T')[0]
          : '',
      applicants: json['applicants_count'] ?? 0,
      status: json['status'] ?? 'active',
      type: json['job_type'] ?? 'Tech',
    );
  }
}

class EmployerJobsScreen extends StatefulWidget {
  const EmployerJobsScreen({super.key});

  @override
  State<EmployerJobsScreen> createState() => _EmployerJobsScreenState();
}

class _EmployerJobsScreenState extends State<EmployerJobsScreen> {
  String _selectedTab = 'active';
  String _searchQuery = '';
  final ApiService _apiService = ApiService();
  late Future<List<Job>> _jobsFuture;

  @override
  void initState() {
    super.initState();
    _refreshJobs();
  }

  void _refreshJobs() {
    setState(() {
      _jobsFuture = _fetchJobs();
    });
  }

  Future<List<Job>> _fetchJobs() async {
    try {
      final response = await _apiService.getEmployerJobs(
        status: _selectedTab == 'all' ? null : _selectedTab,
        search: _searchQuery,
      );
      final List jobsList = response['data']['data'] ?? [];
      return jobsList.map((json) => Job.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load jobs');
    }
  }

  // --- تفعيل الحذف ---
  Future<void> _handleDeleteJob(String jobId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Job'),
        content: const Text('Are you sure you want to delete this job post?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm) {
      try {
        await _apiService
            .deleteJob(jobId); // تأكد من وجود هذه الدالة في ApiService
        _refreshJobs();
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job deleted successfully')));
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Error deleting job')));
      }
    }
  }

  // --- تفعيل تغيير الحالة ---
  Future<void> _handleEditStatus(String jobId, String currentStatus) async {
    String? newStatus = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Change Job Status'),
        children: ['active', 'draft', 'closed'].map((status) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context, status),
            child: Text(status.toUpperCase(),
                style: TextStyle(
                    color:
                        status == currentStatus ? Colors.blue : Colors.black)),
          );
        }).toList(),
      ),
    );

    if (newStatus != null && newStatus != currentStatus) {
      try {
        await _apiService.updateJobStatus(
            jobId, newStatus); // سنضيفها للـ ApiService
        _refreshJobs();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error updating status')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildJobsHeader(),
            _buildJobsTabs(),
            Expanded(
              child: FutureBuilder<List<Job>>(
                future: _jobsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return const Center(child: CircularProgressIndicator());
                  if (snapshot.hasError) return _buildErrorState();
                  if (!snapshot.hasData || snapshot.data!.isEmpty)
                    return _buildEmptyState();

                  final jobs = snapshot.data!;
                  return RefreshIndicator(
                    onRefresh: () async => _refreshJobs(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: jobs.length,
                      itemBuilder: (context, index) =>
                          _buildJobListItem(jobs[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobsHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Job Management',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          TextField(
            onChanged: (value) {
              _searchQuery = value;
              _refreshJobs();
            },
            decoration: InputDecoration(
              hintText: 'Search jobs...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobsTabs() {
    final List<JobTab> tabs = [
      const JobTab(id: 'active', label: 'Active'),
      const JobTab(id: 'draft', label: 'Drafts'),
      const JobTab(id: 'closed', label: 'Closed'),
      const JobTab(id: 'all', label: 'All'),
    ];

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final isSelected = _selectedTab == tab.id;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedTab = tab.id);
              _refreshJobs();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(
                        color: isSelected
                            ? const Color(0xFF2575FC)
                            : Colors.transparent,
                        width: 2)),
              ),
              child: Center(
                child: Text(tab.label,
                    style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected
                            ? const Color(0xFF2575FC)
                            : Colors.grey)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJobListItem(Job job) {
    Color statusColor = job.status == 'active'
        ? Colors.green
        : (job.status == 'draft' ? Colors.orange : Colors.red);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(job.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              _buildStatusBadge(job.status, statusColor),
            ],
          ),
          const SizedBox(height: 8),
          Text('${job.location} • ${job.applicants} applicants',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionButton(Icons.edit_note, 'Status', Colors.blue,
                  () => _handleEditStatus(job.id, job.status)),
              _buildActionButton(
                  Icons.visibility_outlined,
                  'View',
                  Colors.green,
                  () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              EmployerJobDetailsScreen(jobId: job.id)))),
              _buildActionButton(Icons.delete_sweep_outlined, 'Delete',
                  Colors.red, () => _handleDeleteJob(job.id)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4)),
      child: Text(status.toUpperCase(),
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildActionButton(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
        onTap: onTap,
        child: Column(children: [
          Icon(icon, size: 22, color: color),
          Text(label, style: TextStyle(color: color, fontSize: 10))
        ]));
  }

  Widget _buildEmptyState() => const Center(child: Text('No jobs found.'));
  Widget _buildErrorState() => Center(
      child: TextButton(onPressed: _refreshJobs, child: const Text('Retry')));
}
