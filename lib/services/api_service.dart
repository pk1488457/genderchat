import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/message.dart';

class ApiService {
  // CHANGE THIS TO YOUR BACKEND URL
  static const String baseUrl = 'http://YOUR_IP_ADDRESS:3000/api';

  String? _token;

  void setToken(String token) {
    _token = token;
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // Auth
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String gender,
  }) async {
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

    if (response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      final error = json.decode(response.body);
      throw Exception(error['error'] ?? 'Registration failed');
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final error = json.decode(response.body);
      throw Exception(error['error'] ?? 'Login failed');
    }
  }

  // Messages
  Future<List<Message>> getMessages(String roomId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/messages/$roomId'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['messages'] as List)
          .map((m) => Message.fromJson(m))
          .toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }

  Future<Message> sendMessage({
    required String roomId,
    required String content,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/messages'),
      headers: _headers,
      body: json.encode({
        'roomId': roomId,
        'content': content,
      }),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return Message.fromJson(data['message']);
    } else {
      throw Exception('Failed to send message');
    }
  }
}