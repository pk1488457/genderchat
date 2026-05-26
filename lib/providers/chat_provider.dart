import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';

class ChatProvider with ChangeNotifier {
  ApiService? _api; // Will be set from AuthProvider
  final SocketService _socket = SocketService();

  List<Message> _messages = [];
  bool _isLoading = false;
  String? _currentRoom;
  bool _isInitialized = false;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get currentRoom => _currentRoom;
  bool get isConnected => _socket.isConnected;

  // Set API service from AuthProvider
  void setApiService(ApiService api) {
    _api = api;
    print('✅ API Service set in ChatProvider');
  }

  void initialize(String token) {
    if (_isInitialized) return;

    print('🎯 Initializing chat provider with token');
    _socket.connect(token);

    _socket.onNewMessage = (message) {
      print('📥 New message received in provider: ${message.content}');
      if (message.roomId == _currentRoom) {
        bool exists = _messages.any((m) => m.id == message.id);
        if (!exists) {
          _messages.add(message);
          print('✅ Message added. Total: ${_messages.length}');
          notifyListeners();
        }
      }
    };

    _isInitialized = true;
  }

  Future<void> loadMessages(String roomId) async {
    if (_api == null) {
      print('❌ API Service not initialized!');
      return;
    }

    print('📂 Loading messages for room: $roomId');
    _isLoading = true;
    _currentRoom = roomId;
    notifyListeners();

    try {
      _messages = await _api!.getMessages(roomId);
      print('✅ Loaded ${_messages.length} messages');

      await Future.delayed(Duration(milliseconds: 500));
      _socket.joinRoom(roomId);

    } catch (e) {
      print('❌ Error loading messages: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void sendMessage(String content, String senderName) {
    if (_currentRoom == null || content.trim().isEmpty) {
      print('⚠️ Cannot send - room or content empty');
      return;
    }

    print('📤 Sending message: $content');

    _socket.sendMessage(
      roomId: _currentRoom!,
      content: content,
      senderName: senderName,
    );
  }

  void leaveRoom() {
    if (_currentRoom != null) {
      print('👋 Leaving room: $_currentRoom');
      _socket.leaveRoom(_currentRoom!);
      _currentRoom = null;
      _messages = [];
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _socket.disconnect();
    super.dispose();
  }
}