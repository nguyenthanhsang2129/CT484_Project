import 'dart:io';

import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';
import '../models/category_model.dart';
import '../models/chapter_model.dart';
import '../models/story_model.dart';
import 'pocketbase_client.dart';

class StoryService {
  /// **Lấy URL ảnh từ PocketBase**
  String getFileUrl(PocketBase pb, RecordModel record, String fieldName) {
    if (record.data[fieldName] == null || record.data[fieldName].isEmpty) {
      return '';
    }
    return '${pb.baseUrl}/api/files/${record.collectionId}/${record.id}/${record.data[fieldName]}';
  }

  // **Lấy danh sách truyện từ PocketBase**
  Future<List<Story>> fetchStories() async {
    final pb = await getPocketbaseInstance();
    try {
      final response = await pb.collection('stories').getFullList(
            expand: 'authorId,categories,chapters',
          );

      return response.map((record) {
        final expandedUser = record.expand['authorId'];

        List<Category> categories = [];
        if (record.expand['categories'] != null) {
          if (record.expand['categories'] is List) {
            categories = (record.expand['categories'] as List)
                .map((c) => Category.fromJson(c.toJson()))
                .toList();
          }
        }

        List<Chapter> chapters = [];
        if (record.expand['chapters'] != null) {
          if (record.expand['chapters'] is List) {
            chapters = (record.expand['chapters'] as List)
                .map((c) => Chapter.fromJson(c.toJson()))
                .toList();
            chapters.sort((a, b) => a.created.compareTo(b.created));
          }
        }

        String authorName = 'Không xác định';
        if (expandedUser is RecordModel) {
          authorName = expandedUser.data['fullName'] ?? 'Không xác định';
        } else if (expandedUser is List<RecordModel>) {
          authorName = expandedUser
              .map((user) => user.data['fullName'] ?? 'Không xác định')
              .join(', ');
        }

        String coverImageUrl = '';
        if (record.data['corverImage'] != null &&
            record.data['corverImage'].isNotEmpty) {
          coverImageUrl = getFileUrl(pb, record, 'corverImage');
        } else {}

        final story = Story(
          id: record.id,
          title: record.data['title'] ?? '',
          authorId: record.data['authorId'] ?? '',
          authorName: authorName,
          description: record.data['description'] ?? '',
          createdAt: DateTime.parse(
              record.data['created'] ?? DateTime.now().toIso8601String()),
          updatedAt: DateTime.parse(
              record.data['updated'] ?? DateTime.now().toIso8601String()),
          viewCount: record.data['viewCount'] ?? 0,
          categories: categories,
          chapters: chapters,
          coverImage: coverImageUrl,
        );

        return story;
      }).toList();
    } catch (e) {
      print('❌ Lỗi không lấy được danh sách story: $e');
      rethrow;
    }
  }

  /// **Thêm truyện mới**
  Future<Story?> addStory(Story story) async {
    final pb = await getPocketbaseInstance();

    try {
      final record =
          await pb.collection('stories').create(body: story.toJson());
      return Story.fromJson(record.toJson());
    } catch (e) {
      print('Lỗi khi thêm truyện: $e');
      return null;
    }
  }

  /// **Cập nhật truyện**
  Future<Story?> updateStory(String id, Story story, {File? imageFile}) async {
    final pb = await getPocketbaseInstance();
    try {
      final body = {
        'title': story.title,
        'description': story.description,
        'categories':
            story.categories.map((c) => c.id).toList(), // Gửi danh sách ID
      };

      final record = await pb.collection('stories').update(
            id,
            body: body,
            files: imageFile != null
                ? [
                    await http.MultipartFile.fromPath(
                        'corverImage', imageFile.path)
                  ]
                : [],
          );

      return Story.fromJson(record.toJson());
    } catch (e) {
      print('Lỗi khi cập nhật truyện: $e');
      return null;
    }
  }

  /// **Xóa truyện**
  Future<bool> deleteStory(String id) async {
    final pb = await getPocketbaseInstance();

    try {
      await pb.collection('stories').delete(id);
      return true;
    } catch (e) {
      print('Lỗi khi xóa truyện: $e');
      return false;
    }
  }

  Future<void> incrementViewCount(String storyId) async {
    final pb = await getPocketbaseInstance();

    try {
      final story = await pb.collection('stories').getOne(storyId);
      int viewCount = (story.data['viewCount'] ?? 0) + 1; // Sử dụng viewCount
      await pb
          .collection('stories')
          .update(storyId, body: {'viewCount': viewCount});
    } catch (e) {
      print('Lỗi khi tăng lượt xem: $e');
      throw e; // Ném lỗi để xử lý ở nơi gọi
    }
  }
}

extension on List<RecordModel>? {
  get data => null;
}
