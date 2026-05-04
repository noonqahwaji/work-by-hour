// // lib/services/socket_service.dart


// import 'dart:io' as IO;

// class SocketService {
//   static IO.Socket? _socket;
  
//   static void connect(String token, String userId) {
//     _socket = IO.io(
//       'http://your-laravel-app.com:6001',
//       IO.OptionBuilder()
//         .setTransports(['websocket'])
//         .enableAutoConnect()
//         .setExtraHeaders({'Authorization': 'Bearer $token'})
//         .build(),
//     );
    
//     _socket!.onConnect((_) {
//       print('Connected to notifications server');
//       _socket!.emit('subscribe', 'private-employer.notifications.$userId');
//     });
    
//     _socket!.on('notification.sent', (data) {
//       // Handle incoming notification
//       _handleNotification(data);
//     });
    
//     _socket!.onDisconnect((_) {
//       print('Disconnected from notifications server');
//     });
//   }
  
//   static void disconnect() {
//     _socket?.disconnect();
//   }
  
//   static void _handleNotification(Map<String, dynamic> notification) {
//     // Show local notification
//     _showLocalNotification(notification);
    
//     // Update notification count in app
//     // You can use Provider, GetX, or any state management
//   }
  
//   static void _showLocalNotification(Map<String, dynamic> notification) {
//     // Use flutter_local_notifications package for local notifications
//   }
// }