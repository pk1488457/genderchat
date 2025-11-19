import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';

class ChatProvider with ChangeNotifier {
  final ApiService _api = ApiService();
  final SocketService _socket = SocketService();

  List<Message> _messages = [];
  bool _isLoading = false;
  String? _currentRoom;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get currentRoom => _currentRoom;

  void initialize(String token) {
    _socket.connect(token);
    _socket.onNewMessage = (message) {
      if (message.roomId == _currentRoom) {
        _messages.add(message);
        notifyListeners();
      }
    };
  }

  Future<void> loadMessages(String roomId) async {
    _isLoading = true;
    _currentRoom = roomId;
    notifyListeners();

    try {
      _messages = await _api.getMessages(roomId);
      _socket.joinRoom(roomId);
    } catch (e) {
      print('Error loading messages: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void sendMessage(String content, String senderName) {
    if (_currentRoom == null || content.trim().isEmpty) return;

    _socket.sendMessage(
      roomId: _currentRoom!,
      content: content,
      senderName: senderName,
    );
  }

  void leaveRoom() {
    if (_currentRoom != null) {
      _socket.leaveRoom(_currentRoom!);
      _currentRoom = null;
      _messages = [];
      notifyListeners();
    }
  }

  void dispose() {
    _socket.disconnect();
    super.dispose();
  }
}