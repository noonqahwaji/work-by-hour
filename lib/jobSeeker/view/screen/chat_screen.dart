import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChatScreen extends StatefulWidget {
  final int conversationId;
  final String receiverName;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.receiverName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  List messages = [];
  bool isLoading = true;
  int? currentUserId; // لتخزين ID المستخدم الحالي

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  // دالة تهيئة الشاشة: جلب الـ ID ثم جلب الرسائل
  Future<void> _initializeChat() async {
    await _loadCurrentUserId();
    await fetchMessages();
  }

  Future<void> _loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // حاولنا جلبها كـ int، إذا لم تنجح نجلبها كـ String ونحولها
      currentUserId = prefs.getInt('user_id');
    });

    // سطر برمجي هام جداً للتأكد من القيمة في الـ Debug Console
    print("ID المستخدم الحالي المخزن في الجهاز هو: $currentUserId");
  }

  Future<void> fetchMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    try {
      final response = await http.get(
        Uri.parse(
            'http://10.0.2.2:8000/api/conversations/${widget.conversationId}/messages'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        setState(() {
          messages = result['data'];
          isLoading = false;
        });
      }
    } catch (e) {
      print("خطأ في جلب الرسائل: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    String text = _messageController.text;
    _messageController.clear();

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/messages'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'conversation_id': widget.conversationId.toString(),
          'message_text': text,
        },
      );

      if (response.statusCode == 200) {
        fetchMessages(); // إعادة جلب الرسائل لتظهر الجديدة
      }
    } catch (e) {
      print("خطأ في الإرسال: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(widget.receiverName,
            style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          // قائمة الرسائل
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : messages.isEmpty
                    ? const Center(child: Text("ابدأ المحادثة الآن..."))
                    : ListView.builder(
                        reverse: false, // عرض الرسائل من الأقدم للأحدث
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          return _buildMessageBubble(messages[index]);
                        },
                      ),
          ),

          // منطقة إدخال الرسالة
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    // نطبع القيمتين لنقارن بينهما في الترمنال ونعرف لماذا لا يتطابقان
    print(
        "قارن بين sender_id: ${message['sender_id']} و currentUserId: $currentUserId");

    // تحويل الطرفين إلى نصوص String لضمان أن المقارنة لا تفشل بسبب اختلاف الأنواع
    bool isMe = message['sender_id'].toString() == currentUserId.toString();

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          // إذا كنت أنا: أزرق، إذا كان الطرف الآخر: أبيض
          color: isMe ? const Color(0xFF2575FC) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft:
                isMe ? const Radius.circular(16) : const Radius.circular(0),
            bottomRight:
                isMe ? const Radius.circular(0) : const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          message['message_text'],
          style: TextStyle(
            color: isMe ? Colors.white : Colors.black87,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: "اكتب رسالتك هنا...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                fillColor: Colors.grey[200],
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: const Color(0xFF2575FC),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}
