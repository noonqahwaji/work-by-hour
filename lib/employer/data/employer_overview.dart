class EmployerOverview {
  final int activeJobs;
  final int applicants;
  final int interviews;
  final int hired;

  EmployerOverview({
    required this.activeJobs,
    required this.applicants,
    required this.interviews,
    required this.hired,
  });

  factory EmployerOverview.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return EmployerOverview(
      activeJobs: data['active_jobs'] ?? 0,
      applicants: data['applicants'] ?? 0,
      interviews: data['interviews'] ?? 0,
      hired: data['hired'] ?? 0,
    );
  }
}
