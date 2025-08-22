import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../services/pocketbase_client.dart';
import 'user_provider.dart';

class AuthProvider with ChangeNotifier {
  Future<void> tryAutoLogin() async {
    final user = await _authService.getUserFromStore();
    if (_loggedInUser != null) {
      _loggedInUser = user;
      notifyListeners();
    }
    return Future.value();
  }

  late final AuthService _authService;
  User? _loggedInUser;

  AuthProvider() {
    _authService = AuthService(onAuthChange: (User? user) {
      _loggedInUser = user;
      notifyListeners();
    });
  }

  bool get isAuth => _loggedInUser != null;
  User? get user => _loggedInUser;

  Future<User> register(String email, String password, String fullName) async {
    final user = await _authService.register(email, password, fullName);
    _loggedInUser = user;
    notifyListeners();
    return user;
  }

  Future<User> login(String email, String password) async {
    final user = await _authService.login(email, password);
    _loggedInUser = user;
    notifyListeners();
    return user;
  }

  Future<void> logout() async {
    _loggedInUser = null;
    notifyListeners();
    await _authService.logout();
  }
}
