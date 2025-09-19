import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';


import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({ApiService? apiService}) : _api = apiService ?? ApiService();

  final ApiService _api;

  String? _username;
  String? _token;
  Map<String, dynamic>? _userJson;
  String? _errorMessage;
  bool _isLoading = false;

  String? get username => _username;
  String? get token => _token;
  Map<String, dynamic>? get userJson => _userJson;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;

  bool _isLoggedIn = false;

  Future<void> loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final isLogin = prefs.getBool('isLogin') ?? false;

    if ( isLogin) {// or email
      _isLoggedIn = true;
    } else {
      _isLoggedIn = false;
    }

    notifyListeners();
  }

  static Map<String, dynamic> _decodeJson(String jsonStr) {
    return Map<String, dynamic>.from(jsonDecode(jsonStr) as Map);
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Await the login API call
      final result = await _api.login(email: username, password: password);

      // Extract and store user info

      _token = result.token;
      _userJson = result.user;
      print(result.user);
      _username = _userJson?['name'] ?? "";
      notifyListeners();

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', _username??"");
      return true;
    } on ApiException catch (e) {
      // Handle expected API errors
      _errorMessage = e.message;
      return false;
    } catch (e) {
      // Optional: Catch unexpected errors
      _errorMessage = 'Unexpected error: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<void> logout() async {
    _username = null;
    _token = null;
    _userJson = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLogin', false);
    await prefs.remove('username');
    await prefs.remove('token');
    await prefs.remove('user_json');

    notifyListeners();
  }
}


