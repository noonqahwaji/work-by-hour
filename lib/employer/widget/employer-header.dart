import 'package:flutter/material.dart';
import 'dart:async'; // Add this import for Timer

class EmployerHeader extends StatefulWidget {
  final String companyName;
  final Function(String)? onSearch;
  final VoidCallback? onCreateJob;
  final VoidCallback? onNotificationPressed;

  const EmployerHeader({
    super.key,
    required this.companyName,
    this.onSearch,
    this.onCreateJob,
    this.onNotificationPressed,
  });

  @override
  State<EmployerHeader> createState() => _EmployerHeaderState();
}

class _EmployerHeaderState extends State<EmployerHeader> {
  int _notificationCount = 0;
  Timer? _notificationTimer;

  @override
  void initState() {
    super.initState();
    _loadNotificationCount();
    _startNotificationPolling();
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadNotificationCount() async {
    try {
      // Replace with your actual API call
      // final count = await NotificationService.getUnreadCount();
      final count = 3; // Temporary placeholder
      setState(() {
        _notificationCount = count;
      });
    } catch (e) {
      print('Error loading notification count: $e');
    }
  }

  void _startNotificationPolling() {
    _notificationTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _loadNotificationCount();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مرحباً، ${widget.companyName}!',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const Text(
                    'Manage Your Jobs',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              // Notification and Profile
              Row(
                children: [
                  // Notification Icon with Badge
                  // Stack(
                  //   children: [
                  //     IconButton(
                  //       icon: Icon(
                  //         Icons.notifications_outlined,
                  //         color: Colors.grey.shade700,
                  //         size: 22,
                  //       ),
                  //       onPressed: widget.onNotificationPressed ?? () {
                  //         // Default notification action
                  //         // Navigator.push(
                  //         //   context,
                  //         //   MaterialPageRoute(
                  //         //     builder: (context) => NotificationsScreen(),
                  //         //   ),
                  //         // );
                  //       },
                  //     ),
                  //     if (_notificationCount > 0)
                  //       Positioned(
                  //         right: 10,
                  //         top: 10,
                  //         child: Container(
                  //           width: 18,
                  //           height: 18,
                  //           decoration: BoxDecoration(
                  //             color: Colors.red,
                  //             shape: BoxShape.circle,
                  //             border: Border.all(
                  //               color: Colors.white,
                  //               width: 1.5,
                  //             ),
                  //           ),
                  //           child: Center(
                  //             child: Text(
                  //               _notificationCount > 9 ? '9+' : '$_notificationCount',
                  //               style: const TextStyle(
                  //                 color: Colors.white,
                  //                 fontSize: 9,
                  //                 fontWeight: FontWeight.bold,
                  //               ),
                  //             ),
                  //           ),
                  //         ),
                  //       ),
                  //   ],
                  // ),
                  // Profile Avatar
                  GestureDetector(
                    onTap: () {
                      // Open profile
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.shade100,
                        border: Border.all(
                          color: Colors.blue.shade300,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.business,
                        color: Colors.blue,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Search and Create Job Button
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search,
                          color: Colors.grey.shade500,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            onChanged: widget.onSearch,
                            decoration: InputDecoration(
                              hintText: 'Search jobs or applicants...',
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade500,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Create Job Button
              GestureDetector(
                onTap: widget.onCreateJob,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2575FC),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2575FC).withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Post Job',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Helper class for notification service (create this separately)
class NotificationService {
  static Future<int> getUnreadCount() async {
    // Implement your API call here
    // Example:
    // final response = await http.get(
    //   Uri.parse('$baseUrl/notifications/unread-count'),
    //   headers: {'Authorization': 'Bearer $token'},
    // );
    // return jsonDecode(response.body)['data']['count'];

    // Return mock data for now
    await Future.delayed(const Duration(milliseconds: 300));
    return 3;
  }
}

// NotificationsScreen widget (create this separately)
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: const Center(
        child: Text('Notifications Screen'),
      ),
    );
  }
}
