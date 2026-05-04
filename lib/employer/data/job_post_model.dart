class JobPostModel {
  final String title;
  final String description;
  final String category;
  final String jobType;
  final String location;
  final double? salaryMin;
  final double? salaryMax;

  JobPostModel({
    required this.title,
    required this.description,
    required this.category,
    required this.jobType,
    required this.location,
    this.salaryMin,
    this.salaryMax,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'category': category,
        'job_type': jobType,
        'location': location,
        'salary_min': salaryMin,
        'salary_max': salaryMax,
        'status': 'active', // نجعلها مفعلة مباشرة للاختبار
      };
}
