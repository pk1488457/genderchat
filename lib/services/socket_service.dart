import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/message.dart';

class SocketService {
  // CHANGE THIS TO YOUR BACKEND URL
  static const String socketUrl = 'http://YOUR_IP_ADDRESS:3000';

  IO.Socket? _socket;
  Function(Message)? onNewMessage;

  void connect(String token) {
    _socket = IO.io(socketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'auth': {'token': token},
    });

    _socket!.connect();

    _socket!.on('connect', (_) {
      print('✅ Socket connected');
    });

    _socket!.on('new-message', (data) {
      if (onNewMessage != null) {
        onNewMessage!(Message.fromJson(data));
      }
    });

    _socket!.on('disconnect', (_) {
      print('❌ Socket disconnected');
    });

    _socket!.on('error', (error) {
      print('Socket error: $error');
    });
  }

  void joinRoom(String roomId) {
    _socket?.emit('join-room', roomId);
  }

  void leaveRoom(String roomId) {
    _socket?.emit('leave-room', roomId);
  }

  void sendMessage({
    required String roomId,
    required String content,
    required String senderName,
  }) {
    _socket?.emit('send-message', {
      'roomId': roomId,
      'content': content,
      'senderName': senderName,
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
  }
}