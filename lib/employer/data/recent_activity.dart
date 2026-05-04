class RecentActivityItem {
  final String type;
  final String title;
  final String time;
  final Map<String, dynamic> data;

  RecentActivityItem({
    required this.type,
    required this.title,
    required this.time,
    required this.data,
  });

  factory RecentActivityItem.fromJson(Map<String, dynamic> json) {
    return RecentActivityItem(
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      time: json['time'] ?? '',
      data: Map<String, dynamic>.from(json['data'] ?? {}),
    );
  }
}
