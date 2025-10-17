import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _userRole;
  bool _isLoading = true;

  // --- Getters ---
  bool get isAuthenticated => _token != null;
  String? get token => _token;
  String? get userRole => _userRole;
  bool get isLoading => _isLoading;

  // --- API Base URL ---
  // IMPORTANT: For Android emulator, use 10.0.2.2 to access localhost of your machine.
  // For iOS simulator, use localhost or 127.0.0.1.
  // For a physical device, use your computer's network IP address (e.g., http://192.168.1.10:5000).
  static const String _baseUrl = 'http://127.0.0.1:5000';

  // --- Authentication Helper ---
  Future<void> _authenticate(String email, String password, String? role, String endpoint) async {
    final url = Uri.parse('$_baseUrl/$endpoint');
    try {
      final requestBody = {
        'email': email,
        'password': password,
      };

      // Only add 'role' to the body for the signup endpoint
      if (endpoint == 'signup' && role != null) {
        requestBody['role'] = role;
      }

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (endpoint == 'login') {
          // Updated to handle 'access_token' from Flask
          _token = responseData['access_token'];
          _userRole = responseData['user']['role'];

          // Persist auth data
          final prefs = await SharedPreferences.getInstance();
          final userData = json.encode({
            'token': _token,
            'role': _userRole,
          });
          await prefs.setString('userData', userData);

          notifyListeners();
        } else {
          // For signup, we just need to confirm success.
          // The user will be prompted to log in.
          print('Signup successful: ${responseData['message']}');
        }
      } else {
        // Use the 'message' key from the Flask JSON response
        throw Exception(responseData['message'] ?? 'Authentication Failed');
      }
    } catch (error) {
      rethrow;
    }
  }

  // --- Public Methods ---
  Future<void> signup(String email, String password, String role) async {
    return _authenticate(email, password, role, 'signup');
  }

  Future<void> login(String email, String password) async {
    // Role is not needed for login
    return _authenticate(email, password, null, 'login');
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('userData')) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    final extractedUserData = json.decode(prefs.getString('userData')!) as Map<String, dynamic>;
    _token = extractedUserData['token'];
    _userRole = extractedUserData['role'];

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _userRole = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userData');

    notifyListeners();
  }
}

