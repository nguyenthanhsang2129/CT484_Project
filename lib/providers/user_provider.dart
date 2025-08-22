import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/pocketbase_client.dart';
import '../services/user_service.dart';

class UserProvider with ChangeNotifier {
  final UserService _userService = UserService();
  List<User> _users = [];
  List<User> get users => _users;

  User? _currentUser;
  User? get currentUser => _currentUser;

  // Getter cho các thuộc tính của currentUser
  String get id => _currentUser?.id ?? '6rzxsdp3o3kz3me';
  String get name => _currentUser?.fullName ?? 'Người dùng';
  String get email => _currentUser?.email ?? '';
  String get phone => _currentUser?.phone ?? '';
  String get address => _currentUser?.address ?? '';
  String get avatarUrl => _currentUser?.avatarUrl ?? '';

  Future<void> fetchUsers() async {
    try {
      final fetchedUsers = await _userService.fetchUsers();
      _users = fetchedUsers;

      if (_currentUser == null && _users.isNotEmpty) {
        _currentUser = _users.first;
      }

      notifyListeners();
    } catch (e) {
      print("Lỗi khi lấy danh sách users: $e");
    }
  }

  Future<void> fetchUserById(String id) async {
    try {
      print("📡 Gửi yêu cầu lấy user với ID: $id");
      final fetchedUser = await _userService.fetchUserById(id);

      if (fetchedUser != null) {
        _currentUser = fetchedUser;
        print("✅ Dữ liệu user nhận được: ${_currentUser!.toJson()}");
        notifyListeners();
      } else {
        print("⚠️ Không tìm thấy user với ID: $id");
      }
    } catch (e) {
      print("❌ Lỗi khi lấy thông tin user: $e");
    }
  }

  User? getUserById(String id) {
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateUserInfo(
    String fullName,
    String email,
    String phone,
    String address,
    String avatarUrl,
  ) async {
    if (_currentUser == null) return;
    await updateUser(
      id: _currentUser!.id,
      fullName: fullName,
      email: email,
      phone: phone,
      address: address,
      avatarUrl: avatarUrl,
    );
  }

  Future<void> updateUser({
    required String id,
    required String fullName,
    required String email,
    required String phone,
    required String address,
    required String avatarUrl,
  }) async {
    try {
      await _userService.updateUser(
        id,
        fullName,
        email,
        phone,
        address,
        avatarUrl,
      );

      _users = _users.map((user) {
        if (user.id == id) {
          return User(
            id: id,
            fullName: fullName,
            email: email,
            phone: phone,
            address: address,
            avatarUrl: avatarUrl,
            storiesCreated: user.storiesCreated,
            followers: user.followers,
            following: user.following,
          );
        }
        return user;
      }).toList();

      if (_currentUser != null && _currentUser!.id == id) {
        _currentUser = User(
          id: id,
          fullName: fullName,
          email: email,
          phone: phone,
          address: address,
          avatarUrl: avatarUrl,
          storiesCreated: _currentUser!.storiesCreated,
          followers: _currentUser!.followers,
          following: _currentUser!.following,
        );
      }

      notifyListeners();
    } catch (e) {
      print("Lỗi khi cập nhật thông tin user: $e");
      rethrow;
    }
  }

  Future<void> updateUserWithAvatar({
    required String id,
    required String fullName,
    required String email,
    required String phone,
    required String address,
    required String avatarUrl,
    File? avatarFile,
  }) async {
    try {
      final updatedUser = await _userService.updateUser(
        id,
        fullName,
        email,
        phone,
        address,
        avatarUrl,
        avatarFile: avatarFile,
      );

      _users = _users.map((user) {
        if (user.id == id) return updatedUser;
        return user;
      }).toList();

      if (_currentUser != null && _currentUser!.id == id) {
        _currentUser = updatedUser;
      }

      notifyListeners();
    } catch (e) {
      print("Lỗi khi cập nhật thông tin user có avatar: $e");
      rethrow;
    }
  }
}
