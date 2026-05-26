import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/message.dart';

class SocketService {
  // ⚠️ CHANGE THIS TO YOUR BACKEND URL
  static const String socketUrl = 'https://genderchat-backend.onrender.com';

  IO.Socket? _socket;
  Function(Message)? onNewMessage;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  void connect(String token) {
    print('🔌 Attempting to connect to: $socketUrl');

    _socket = IO.io(socketUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setAuth({'token': token})
            .build()
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      print('✅ Socket connected successfully');
      _isConnected = true;
    });

    _socket!.on('new-message', (data) {
      print('📨 Received new message: $data');
      if (onNewMessage != null) {
        try {
          onNewMessage!(Message.fromJson(data));
        } catch (e) {
          print('❌ Error parsing message: $e');
        }
      }
    });

    _socket!.onDisconnect((_) {
      print('❌ Socket disconnected');
      _isConnected = false;
    });

    _socket!.onError((error) {
      print('❌ Socket error: $error');
      _isConnected = false;
    });

    _socket!.onConnectError((error) {
      print('❌ Connection error: $error');
      _isConnected = false;
    });
  }

  void joinRoom(String roomId) {
    if (_socket != null && _isConnected) {
      print('🚪 Joining room: $roomId');
      _socket!.emit('join-room', roomId);
    } else {
      print('⚠️ Cannot join room - socket not connected');
    }
  }

  void leaveRoom(String roomId) {
    if (_socket != null && _isConnected) {
      print('🚪 Leaving room: $roomId');
      _socket!.emit('leave-room', roomId);
    }
  }

  void sendMessage({
    required String roomId,
    required String content,
    required String senderName,
  }) {
    if (_socket != null && _isConnected) {
      print('📤 Sending message to room $roomId: $content');
      _socket!.emit('send-message', {
        'roomId': roomId,
        'content': content,
        'senderName': senderName,
      });
    } else {
      print('⚠️ Cannot send message - socket not connected');
    }
  }

  void disconnect() {
    print('🔌 Disconnecting socket');
    _socket?.disconnect();
    _socket?.dispose();
    _isConnected = false;
  }
}