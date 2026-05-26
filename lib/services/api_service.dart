import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/message.dart';

class ApiService {
  // ⚠️ CHANGE THIS TO YOUR BACKEND URL
  static const String baseUrl = 'https://genderchat-backend.onrender.com/api';

  String? _token;

  void setToken(String? token) {
    _token = token;
    print('🔑 API Service token set: ${token != null ? "YES" : "NO"}');
  }

  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
      print('✅ Adding Authorization header');
    } else {
      print('⚠️ No token available for request');
    }

    return headers;
  }

  // Auth
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String gender,
  }) async {
    print('📝 Registering user: $email');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
          'gender': gender,
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        // Set token immediately after registration
        if (data['token'] != null) {
          setToken(data['token']);
        }
        return data;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Registration failed');
      }
    } catch (e) {
      print('❌ Registration error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    print('🔐 Logging in user: $email');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Set token immediately after login
        if (data['token'] != null) {
          setToken(data['token']);
        }
        return data;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['error'] ?? 'Login failed');
      }
    } catch (e) {
      print('❌ Login error: $e');
      rethrow;
    }
  }

  // Messages
  Future<List<Message>> getMessages(String roomId) async {
    print('📥 Getting messages for room: $roomId');
    print('🔑 Current token: ${_token != null ? "Present" : "NULL"}');

    if (_token == null) {
      throw Exception('No authentication token available');
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/$roomId'),
        headers: _headers,
      );

      print('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final messagesList = (data['messages'] as List)
            .map((m) => Message.fromJson(m))
            .toList();
        print('✅ Loaded ${messagesList.length} messages');
        return messagesList;
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        print('Error response: ${response.body}');
        throw Exception('Failed to load messages');
      }
    } catch (e) {
      print('❌ Error getting messages: $e');
      rethrow;
    }
  }

  Future<Message> sendMessage({
    required String roomId,
    required String content,
  }) async {
    print('📤 Sending message to room: $roomId');
    print('🔑 Current token: ${_token != null ? "Present" : "NULL"}');

    if (_token == null) {
      throw Exception('No authentication token available');
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/messages'),
        headers: _headers,
        body: json.encode({
          'roomId': roomId,
          'content': content,
        }),
      );

      print('Response status: ${response.statusCode}');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return Message.fromJson(data['message']);
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        print('Error response: ${response.body}');
        throw Exception('Failed to send message');
      }
    } catch (e) {
      print('❌ Error sending message: $e');
      rethrow;
    }
  }
}