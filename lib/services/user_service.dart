import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:http/http.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:image/image.dart' as img;
import '../models/user_model.dart';
import 'pocketbase_client.dart';

class UserService {
  Future<File> _compressImage(File imageFile) async {
    try {
      // Đọc ảnh gốc
      final bytes = await imageFile.readAsBytes();
      img.Image? originalImage = img.decodeImage(bytes);

      if (originalImage == null) {
        throw Exception('Không thể đọc file ảnh');
      }
      // Thử các kích thước khác nhau để fit trong 5KB
      final sizes = [100, 80, 60, 50, 40, 30];

      for (int size in sizes) {
        // Resize ảnh
        img.Image resizedImage =
            img.copyResize(originalImage, width: size, height: size);

        // Nén với chất lượng thấp
        List<int> compressedBytes = img.encodeJpg(resizedImage, quality: 30);

        // Nếu nhỏ hơn 4.5KB (để có buffer), sử dụng kích thước này
        if (compressedBytes.length < 4500) {
          final originalDir = imageFile.parent;
          final compressedFile = File(
              '${originalDir.path}/compressed_avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
          await compressedFile.writeAsBytes(compressedBytes);

          return compressedFile;
        }
      }

      // Nếu vẫn không fit, sử dụng kích thước nhỏ nhất
      img.Image finalImage =
          img.copyResize(originalImage, width: 25, height: 25);
      List<int> finalBytes = img.encodeJpg(finalImage, quality: 20);

      final originalDir = imageFile.parent;
      final compressedFile = File(
          '${originalDir.path}/compressed_avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await compressedFile.writeAsBytes(finalBytes);

      return compressedFile;
    } catch (e) {
      rethrow;
    }
  }

  String getFileUrl(PocketBase pb, RecordModel record, String fieldName) {
    if (record.data[fieldName] == null || record.data[fieldName].isEmpty) {
      return '';
    }
    return '${pb.baseUrl}/api/files/${record.collectionId}/${record.id}/${record.data[fieldName]}';
  }

  Future<List<User>> fetchUsers() async {
    final pb = await getPocketbaseInstance();
    try {
      final response = await pb.collection('users').getFullList();
      // Kiểm tra dữ liệu
      return response.map((record) {
        final avatarUrl = getFileUrl(pb, record, 'avatarUrl');
        print("Avatar URL for ${record.id}: $avatarUrl");
        return User(
          id: record.id,
          email: record.data['email'] ?? '',
          fullName: record.data['fullName'] ?? 'Người dùng',
          phone: record.data['phone'] ?? '',
          address: record.data['address'] ?? '',
          avatarUrl: record.data['avatarUrl'] != null
              ? getFileUrl(pb, record, 'avatarUrl')
              : '',
        );
      }).toList();
    } catch (error) {
      print('❌ Lỗi khi lấy danh sách users: $error');
      rethrow;
    }
  }

  Future<User?> fetchUserById(String userId) async {
    final pb = await getPocketbaseInstance();
    try {
      final record = await pb.collection('users').getOne(userId);

      return User(
        id: record.id,
        email: record.data['email'] ?? '',
        fullName: record.data['fullName'] ?? 'Người dùng',
        phone: record.data['phone'] ?? '',
        address: record.data['address'] ?? '',
        avatarUrl: record.data['avatarUrl'] != null
            ? getFileUrl(pb, record, 'avatarUrl')
            : '',
      );
    } catch (error) {
      print('❌ Lỗi khi lấy thông tin user từ PocketBase: $error');
      return null;
    }
  }

  Future<User> updateUser(
    String id,
    String fullName,
    String email,
    String phone,
    String address,
    String avatarUrl, {
    File? avatarFile,
  }) async {
    final pb = await getPocketbaseInstance();
    try {
      final body = {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'address': address,
      };

      RecordModel updatedRecord;
      if (avatarFile != null) {
        print('Đường dẫn file: ${avatarFile.path}');
        print('File tồn tại: ${await avatarFile.exists()}');

        File compressedFile = await _compressImage(avatarFile);

        List<MultipartFile> files = [
          await MultipartFile.fromPath('avatarUrl', compressedFile.path),
        ];
        updatedRecord = await pb.collection('users').update(
              id,
              body: body,
              files: files,
            );

        try {
          await compressedFile.delete();
        } catch (e) {
          print('⚠️ Không thể xóa file tạm: $e');
        }
      } else {
        updatedRecord = await pb.collection('users').update(id, body: body);
      }

      return User(
        id: updatedRecord.id,
        email: updatedRecord.data['email'] ?? '',
        fullName: updatedRecord.data['fullName'] ?? 'Người dùng',
        phone: updatedRecord.data['phone'] ?? '',
        address: updatedRecord.data['address'] ?? '',
        avatarUrl: updatedRecord.data['avatarUrl'] != null
            ? getFileUrl(pb, updatedRecord, 'avatarUrl')
            : '',
      );
    } catch (error) {
      print('❌ Lỗi khi cập nhật thông tin user: $error');
      rethrow;
    }
  }

  Future<Map<String, String>> fetchAllUsers() async {
    final pb = await getPocketbaseInstance();
    try {
      final users = await pb.collection('users').getFullList();
      return {for (var user in users) user.id: user.data['fullName'] ?? ''};
    } catch (e) {
      print('❌ Lỗi khi lấy danh sách user: $e');
      return {};
    }
  }
}
