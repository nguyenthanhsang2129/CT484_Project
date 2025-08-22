import 'dart:io';

// import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../models/chapter_model.dart';
import '../models/follow_model.dart';
import '../models/story_model.dart';
// import '../models/user_model.dart';
import '../services/chapter_service.dart';
import '../services/pocketbase_client.dart';
import '../services/story_service.dart';
import '../services/user_service.dart';
import '../models/category_model.dart';
import 'auth_provider.dart';
import 'follow_provider.dart';
import 'user_provider.dart';

class StoryProvider with ChangeNotifier {
  final StoryService _storyService = StoryService();
  final UserService _userService = UserService();

  // final UserProvider _userProvider = UserProvider();
  final FollowProvider _followProvider = FollowProvider();

  List<Story> _stories = [];

  String? _currentUserId;

  List<Story> get stories => _stories;

  StoryProvider() {
    _initialize();
  }

  // Khởi tạo dữ liệu

  Future<void> _initialize() async {
    final pb = await getPocketbaseInstance();
    final userId = pb.authStore.record?.id;

    if (userId != null) {
      final user = await _userService.fetchUserById(userId);
      _currentUserId = user?.id;

      print("🔍 _currentUserId đã cập nhật: $_currentUserId");
    }

    await loadStories();
  }

  /// **Tải danh sách truyện từ PocketBase**
  Future<void> loadStories() async {
    try {
      final pb = await getPocketbaseInstance();
      final fetchedStories = await _storyService.fetchStories();

      // Log each story's raw data
      for (int i = 0; i < fetchedStories.length; i++) {
        final story = fetchedStories[i];
      }

      _stories = fetchedStories;

      for (var story in _stories) {
        await loadChaptersForStory(story.id);
      }
    } catch (error) {
      print('❌ Lỗi khi tải danh sách truyện: $error');
    }
  }

  // Thêm phương thức để cập nhật _currentUserId từ bên ngoài
  void updateCurrentUserId(String? userId) {
    _currentUserId = userId;
    loadStories(); // Tải lại danh sách truyện khi userId thay đổi
  }

  Future<String?> addStory({
    required String title,
    required String description,
    required List<Category> categories,
    required File imageFile,
    required BuildContext context,
  }) async {
    final fileExtension = imageFile.path.split('.').last.toLowerCase();
    final allowedExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
    if (!allowedExtensions.contains(fileExtension)) {
      return 'Chỉ hỗ trợ file ảnh: ${allowedExtensions.join(', ')}';
    }

    final fileSizeInMB = (await imageFile.length()) / (1024 * 1024);
    if (fileSizeInMB > 5) {
      return 'File ảnh không được vượt quá 5MB';
    }

    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.currentUser;

    if (currentUser == null) {
      return 'Bạn cần đăng nhập để đăng truyện';
    }

    if (categories.isEmpty) {
      return 'Vui lòng chọn ít nhất một thể loại';
    }

    try {
      final pb = await getPocketbaseInstance();

      final storyData = {
        'title': title,
        'description': description,
        'authorId': currentUser.id,
        'authorName': currentUser.fullName,
        'viewCount': 0,
      };

      final record = await pb.collection('stories').create(body: storyData);

      final fieldNames = [
        'corverImage',
        'coverImage',
        'image',
        'cover',
        'thumbnail'
      ];
      bool uploadSuccess = false;
      String? uploadError;

      for (String fieldName in fieldNames) {
        try {
          final multipartFile =
              await http.MultipartFile.fromPath(fieldName, imageFile.path);

          final updateBody = {
            'categories': categories.map((c) => c.id).toList()
          };

          await pb.collection('stories').update(
                record.id,
                files: [multipartFile],
                body: updateBody,
              );

          uploadSuccess = true;
          break;
        } catch (fieldError) {
          uploadError = fieldError.toString();
          continue;
        }
      }

      if (!uploadSuccess) {
        try {
          final updateBody = {
            'categories': categories.map((c) => c.id).toList()
          };
          await pb.collection('stories').update(record.id, body: updateBody);

          await loadStories();
          return 'Truyện đã được tạo nhưng không thể upload ảnh. Vui lòng thử upload ảnh sau.';
        } catch (fallbackError) {
          return 'Không thể tạo truyện. Lỗi: $uploadError';
        }
      }

      await loadStories();

      return null;
    } catch (error) {
      final errorString = error.toString().toLowerCase();
      if (errorString.contains('connection') ||
          errorString.contains('network')) {
        return 'Lỗi kết nối mạng. Vui lòng kiểm tra internet và thử lại.';
      }
      if (errorString.contains('401') || errorString.contains('unauthorized')) {
        return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
      }
      if (errorString.contains('413') ||
          errorString.contains('too large') ||
          errorString.contains('payload')) {
        return 'File ảnh quá lớn. Vui lòng chọn ảnh nhỏ hơn 5MB.';
      }
      if (errorString.contains('400') || errorString.contains('bad request')) {
        return 'Lỗi cấu hình server. Vui lòng liên hệ admin.';
      }
      if (errorString.contains('404') || errorString.contains('not found')) {
        return 'Không tìm thấy collection stories trong database.';
      }

      return 'Đăng truyện thất bại: ${error.toString()}';
    }
  }

  /// **Cập nhật truyện**
  Future<void> updateStory(Story updatedStory, {File? imageFile}) async {
    final newStory = await _storyService
        .updateStory(updatedStory.id, updatedStory, imageFile: imageFile);
    if (newStory != null) {
      final index = _stories.indexWhere((story) => story.id == updatedStory.id);
      if (index >= 0) {
        _stories[index] = newStory;
        await Future.delayed(const Duration(seconds: 1));
        notifyListeners();
      }
    }
  }

  /// **Xóa truyện**
  Future<void> deleteStory(String storyId) async {
    final success = await _storyService.deleteStory(storyId);
    if (success) {
      _stories.removeWhere((story) => story.id == storyId);
      notifyListeners();
    }
  }

  /// **Tìm truyện theo ID**
  Story? findById(String id) {
    try {
      return _stories.firstWhere((story) => story.id == id);
    } catch (e) {
      return null;
    }
  }

  Chapter? findChapterById(String chapterId) {
    for (var story in _stories) {
      try {
        return story.chapters.firstWhere((chapter) => chapter.id == chapterId);
      } catch (e) {
        continue;
      }
    }
    return null;
  }

  /// **Lọc truyện theo thể loại**
  List<Story> filterByCategory(String category) {
    return _stories
        .where((story) => story.categories.contains(category))
        .toList();
  }

  List<Story> getFilteredStories(String category, String query) {
    return _stories.where((story) {
      bool matchesCategory = category == "Tất cả" ||
          story.categories.any((c) => c.name == category);

      bool matchesQuery =
          story.title.toLowerCase().contains(query.toLowerCase());

      return matchesCategory && matchesQuery;
    }).toList();
  }

  /// **Tìm kiếm truyện**
  List<Story> searchStories(String query) {
    final lowercaseQuery = query.toLowerCase();
    return _stories.where((story) {
      return story.title.toLowerCase().contains(lowercaseQuery) ||
          story.authorName.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  /// **Tăng số lượt xem của truyện**
  Future<void> incrementViewCount(String storyId) async {
    final pb = await getPocketbaseInstance();

    try {
      // Tăng viewCount trên PocketBase
      await pb.collection('stories').update(
        storyId,
        body: {'viewCount+': 1}, // Tăng viewCount trực tiếp
      );

      // Lấy lại thông tin truyện từ PocketBase để cập nhật _stories
      final updatedStory = await pb.collection('stories').getOne(storyId);
      final storyIndex = _stories.indexWhere((story) => story.id == storyId);
      if (storyIndex >= 0) {
        _stories[storyIndex] = _stories[storyIndex].copyWith(
          viewCount: updatedStory.data['viewCount'], // Cập nhật viewCount
        );
        print('Lượt xem sau khi tăng: ${updatedStory.data['viewCount']}');
        notifyListeners(); // Thông báo cho giao diện
      } else {
        print(
            'Không tìm thấy truyện với ID: $storyId trong danh sách _stories');
      }
    } catch (e) {
      print('Lỗi khi tăng lượt xem: $e');
      throw Exception('Không thể tăng lượt xem: $e');
    }
  }

  void syncFollows(List<Follow> follows) {
    _followProvider.setFollows(follows);
    notifyListeners();
  }

  // Theo dõi truyện
  List<Story> get followedStories {
    final followedStoryIds =
        _followProvider.getStoryIdsByType(_currentUserId!, 'follow');
    final result =
        _stories.where((story) => followedStoryIds.contains(story.id)).toList();
    return result;
  }

  // Truyện yêu thích
  List<Story> get favoriteStories {
    final favoriteStoryIds =
        _followProvider.getStoryIdsByType(_currentUserId!, 'favorite');

    final result =
        _stories.where((story) => favoriteStoryIds.contains(story.id)).toList();
    return result;
  }

  // Truyện đọc sau
  List<Story> get readLaterStories {
    final readLaterStoryIds =
        _followProvider.getStoryIdsByType(_currentUserId!, 'read_later');
    final result = _stories
        .where((story) => readLaterStoryIds.contains(story.id))
        .toList();
    return result;
  }

  /// **Truyện đã đăng**
  List<Story> get myStories {
    return _stories.where((story) => story.authorId == _currentUserId).toList();
  }

  List<Story> get allStories => _stories;

  /// Hàm cập nhật danh sách truyện
  void setStories(List<Story> stories) {
    _stories = stories;
    notifyListeners();
  }

  Future<void> loadChaptersForStory(String storyId) async {
    try {
      final ChapterService chapterService = ChapterService();
      final chapters = await chapterService.getChaptersByStory(storyId);

      final storyIndex = _stories.indexWhere((story) => story.id == storyId);
      if (storyIndex >= 0) {
        _stories[storyIndex] =
            _stories[storyIndex].copyWith(chapters: chapters);
        notifyListeners();
      }
    } catch (error) {
      print('❌ Error loading chapters: $error');
    }
  }

  List<Story> getStoriesByUpdateTime() {
    final List<Story> stories =
        List.from(_stories); // Explicitly declare List<Story>
    stories.sort((a, b) {
      // Get the latest update time of chapters if available
      final aLatestUpdate = a.chapters.isNotEmpty
          ? a.chapters
              .map((c) => c.updated)
              .reduce((max, e) => e.isAfter(max) ? e : max)
          : a.createdAt;

      final bLatestUpdate = b.chapters.isNotEmpty
          ? b.chapters
              .map((c) => c.updated)
              .reduce((max, e) => e.isAfter(max) ? e : max)
          : b.createdAt;

      return bLatestUpdate.compareTo(aLatestUpdate); // Compare latest updates
    });
    return stories;
  }
}
