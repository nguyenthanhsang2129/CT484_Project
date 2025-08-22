import 'dart:developer' as developer;
import 'package:pocketbase/pocketbase.dart';
import '../models/user_model.dart';
import 'pocketbase_client.dart';

class AuthService {
  void Function(User? user)? onAuthChange;

  AuthService({this.onAuthChange}) {
    if (onAuthChange != null) {
      getPocketbaseInstance().then((pb) {
        pb.authStore.onChange.listen((event) {
          onAuthChange!(event.record == null
              ? null
              : User.fromJson(event.record!.toJson()));
        });
      });
    }
  }

  Future<User> register(String email, String password, String fullName) async {
    final pb = await getPocketbaseInstance();

    try {
      final record = await pb.collection('users').create(body: {
        'email': email,
        'password': password,
        'passwordConfirm': password,
        'fullName': fullName,
      });

      // Kiểm tra nội dung JSON
      final userJson = record.toJson();
      developer.log('Signup response: $userJson');

      // Chỉ kiểm tra 'id', bỏ qua 'email' vì PocketBase không trả nó
      if (!userJson.containsKey('id')) {
        throw Exception(
            'Signup failed: Invalid user data. Response: $userJson');
      }

      return User.fromJson(userJson);
    } catch (error) {
      if (error is ClientException) {
        throw Exception(
            'Failed to create record: ${error.response['message']}');
      }
      throw Exception('An error occurred during signup: ${error.toString()}');
    }
  }

  Future<User> login(String email, String password) async {
    final pb = await getPocketbaseInstance();

    try {
      final authRecord =
          await pb.collection('users').authWithPassword(email, password);
      if (authRecord.record == null) {
        throw Exception('Login failed: No user record found');
      }
      final userJson = authRecord.record.toJson();
      developer.log('Login response: $userJson');
      if (userJson['email'] == null || userJson['id'] == null) {
        throw Exception('Login failed: Invalid user data');
      }
      return User.fromJson(userJson);
    } catch (error) {
      if (error is ClientException) {
        print(error);
        throw Exception('Failed to login: ${error.response['message']}');
      }
      throw Exception('An error occurred during login: ${error.toString()}');
    }
  }

  Future<void> logout() async {
    final pb = await getPocketbaseInstance();
    pb.authStore.clear();
  }

  Future<User?> getUserFromStore() async {
    final pb = await getPocketbaseInstance();
    final model = pb.authStore.record;

    if (model == null) {
      return null;
    }

    return User.fromJson(model.toJson());
  }
}
