import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teacher/Model/LoginModel.dart';


class LoginProvider with ChangeNotifier {
  bool _loading = false;
  String? _error;
  LoginModel? _loginModel;

  bool get loading => _loading;
  String? get error => _error;
  LoginModel? get loginModel => _loginModel;

  Future<bool> login(String username, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      // Call your API here. Replace with your own service:
      final loginData = await AuthService.login(username, password);

      if (loginData.success == true && loginData.data?.token != null) {
        _loginModel = loginData;

        // Store token and username (DO NOT store password)
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', loginData.data!.token!);
        await prefs.setString('username', username);

        _loading = false;
        notifyListeners();
        return true;
      } else {
        _error = loginData.message ?? 'Login failed';
      }
    } catch (e) {
      _error = 'An error occurred';
    }

    _loading = false;
    notifyListeners();
    return false;
  }

  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return token != null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('username');
    _loginModel = null;
    notifyListeners();
  }
}




class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  String _teacherName = '';
  String _teacherId = '';

  bool get isAuthenticated => _isAuthenticated;

  String get teacherName => _teacherName;

  String get teacherId => _teacherId;

  void logout() {
    _isAuthenticated = false;
    _teacherName = '';
    _teacherId = '';
    notifyListeners();
  }

}


class AuthService {
  static const String baseUrl = 'http://192.168.1.56:8000';

  /// Logs in the user with [username] and [password].
  /// Returns a [LoginModel] on success.
  static Future<LoginModel> login(String username, String password) async {
    final url = Uri.parse('$baseUrl/user/login');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}),
      );
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200||response.statusCode == 201) {
        final json = jsonDecode(response.body);
        print('Decoded JSON response: $json');
        return LoginModel.fromJson(json);
      } else {
        print('Server error: ${response.statusCode} with body ${response.body}');
        // Handle non-200 HTTP responses
        return LoginModel(
          success: false,
          message: "Server error: ${response.statusCode}",
          data: null,
        );
      }
    } catch (e) {
      print('Exception caught in _fetchAttendanceData: $e');
      print(e);
      // Handle error (e.g. network, parsing)
      return LoginModel(
        success: false,
        message: "Error: $e",
        data: null,
      );
    }
  }
}
