import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart'; // لتنسيق الوقت
import 'chat_screen.dart';

class JobSeekerMessagesScreen extends StatefulWidget {
  const JobSeekerMessagesScreen({super.key});

  @override
  State<JobSeekerMessagesScreen> createState() =>
      _JobSeekerMessagesScreenState();
}

class _JobSeekerMessagesScreenState extends State<JobSeekerMessagesScreen> {
  List conversations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchConversations();
  }

  Future<void> fetchConversations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/conversations'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        setState(() {
          conversations = result['data'];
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
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFE), // خلفية ناعمة جداً
      appBar: AppBar(
        title: const Text('conversations',
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 22)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black54),
            onPressed: () {}, // يمكنك إضافة بحث لاحقاً
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildHeaderStats(),
                Expanded(
                  child: conversations.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: fetchConversations,
                          child: ListView.builder(
                            padding: const EdgeInsets.only(top: 10),
                            itemCount: conversations.length,
                            itemBuilder: (context, index) {
                              final chat = conversations[index];
                              return _buildConversationItem(chat);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  // إحصائية بسيطة تعطي شكلاً احترافياً أعلى القائمة
  Widget _buildHeaderStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Text(
            "you have ${conversations.length}  active convrsation",
            style: TextStyle(
                color: Colors.grey.shade600, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationItem(Map<String, dynamic> chat) {
    // تنسيق الوقت من التوقيت القادم من السيرفر
    String time = "";
    if (chat['updated_at'] != null) {
      DateTime dt = DateTime.parse(chat['updated_at']);
      time = DateFormat('hh:mm a').format(dt);
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              conversationId: chat['id'],
              receiverName: chat['other_user_name'],
            ),
          ),
        ).then((_) => fetchConversations()); // تحديث القائمة عند العودة
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            // الأفاتار مع مؤشر حالة بسيط
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFF2575FC).withOpacity(0.1),
                  child: Text(
                    chat['other_user_name'][0].toUpperCase(),
                    style: const TextStyle(
                        color: Color(0xFF2575FC),
                        fontWeight: FontWeight.bold,
                        fontSize: 18),
                  ),
                ),
                Positioned(
                  right: 1,
                  bottom: 1,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 15),
            // نصوص المحادثة
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        chat['other_user_name'],
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        time,
                        style: TextStyle(
                            color: Colors.grey.shade400, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    chat['last_message'] ?? 'لا توجد رسائل بعد',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 12, color: Colors.black26),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.chat_bubble_outline_rounded,
                size: 60, color: Colors.blue.shade200),
          ),
          const SizedBox(height: 20),
          const Text('صندوق الوارد فارغ',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54)),
          const SizedBox(height: 8),
          const Text('تواصل مع أصحاب العمل وستظهر رسائلك هنا',
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
