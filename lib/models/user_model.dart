import 'package:flutter_dotenv/flutter_dotenv.dart';

class User {
  final String id;
  final String fullName;
  final String phone;
  final String address;
  final String email;
  final String avatarUrl;
  final List<String> storiesCreated;
  final List<String> followers;
  final List<String> following;

  User({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.email,
    this.avatarUrl = '',
    this.storiesCreated = const [],
    this.followers = const [],
    this.following = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    String baseUrl = dotenv.env['POCKETBASE_URL'] ?? 'http://localhost:8090';
    String? avatar = json['avatarUrl']; // Đồng bộ với UserService
    String avatarUrl = (avatar != null && avatar.isNotEmpty)
        ? "$baseUrl/api/files/users/${json['id']}/$avatar"
        : '';

    return User(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? 'Người dùng',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatarUrl: avatarUrl,
      storiesCreated: List<String>.from(json['storiesCreated'] ?? []),
      followers: List<String>.from(json['followers'] ?? []),
      following: List<String>.from(json['following'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phone': phone,
      'address': address,
      'email': email,
      'avatarUrl': avatarUrl.isNotEmpty
          ? avatarUrl.split('/').last
          : null, // Chỉ gửi tên file
      'storiesCreated': storiesCreated,
      'followers': followers,
      'following': following,
    };
  }

  User copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? address,
    String? email,
    String? avatarUrl,
    List<String>? storiesCreated,
    List<String>? followers,
    List<String>? following,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      storiesCreated: storiesCreated ?? this.storiesCreated,
      followers: followers ?? this.followers,
      following: following ?? this.following,
    );
  }
}
