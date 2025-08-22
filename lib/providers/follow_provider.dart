import 'package:flutter/foundation.dart';
import '../models/follow_model.dart';
import '../services/follow_service.dart';

class FollowProvider with ChangeNotifier {
  final FollowService _followService = FollowService();
  List<Follow> _follows = [];

  List<Follow> get follows => _follows;

  Future<void> loadFollows(String userId) async {
    try {
      _follows = await _followService.getUserFollows(userId);

      print("🔍 _follows sau khi tải:");
      for (var follow in _follows) {
        print(
            "📌 Follow: userId=${follow.userId}, storyId=${follow.storyId}, type=${follow.type}");
      }

      print("✅ followedStoryIds: $followedStoryIds");

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Lỗi khi tải danh sách follows: $e');
    }
  }

  /// **Lấy danh sách ID truyện đã theo dõi**
  List<String> get followedStoryIds {
    return _follows
        .where((follow) => follow.type == 'follow')
        .map((follow) => follow.storyId)
        .toList();
  }

  List<String> get favoritedStoryIds {
    return _follows
        .where((follow) => follow.type == 'favorite')
        .map((follow) => follow.storyId)
        .toList();
  }

  List<String> get readLaterStoryIds {
    return _follows
        .where((follow) => follow.type == 'read_later')
        .map((follow) => follow.storyId)
        .toList();
  }

  /// ✅ Kiểm tra trạng thái theo dõi
  bool isFollowing(String userId, String storyId) {
    return _follows.any(
      (follow) =>
          follow.userId == userId &&
          follow.storyId == storyId &&
          follow.type == 'follow',
    );
  }

  /// ✅ Kiểm tra trạng thái yêu thích
  bool isFavorite(String userId, String storyId) {
    return _follows.any(
      (follow) =>
          follow.userId == userId &&
          follow.storyId == storyId &&
          follow.type == 'favorite',
    );
  }

  /// ✅ Kiểm tra trạng thái xem sau
  bool isReadLater(String userId, String storyId) {
    return _follows.any(
      (follow) =>
          follow.userId == userId &&
          follow.storyId == storyId &&
          follow.type == 'read_later',
    );
  }

  /// ✅ Toggle Theo dõi
  Future<void> toggleFollow(String userId, String storyId) async {
    await _followService.toggleFollow(userId, storyId, 'follow');
    await loadFollows(userId);
    notifyListeners();
  }

  /// ✅ Toggle Yêu thích
  Future<void> toggleFavorite(String userId, String storyId) async {
    await _followService.toggleFollow(userId, storyId, 'favorite');
    await loadFollows(userId);
    notifyListeners();
  }

  /// ✅ Toggle Xem sau
  Future<void> toggleReadLater(String userId, String storyId) async {
    await _followService.toggleFollow(userId, storyId, 'read_later');
    await loadFollows(userId);
    notifyListeners();
  }

  List<String> getStoryIdsByType(String userId, String type) {
    return follows
        .where((follow) => follow.userId == userId && follow.type == type)
        .map((follow) => follow.storyId)
        .toList();
  }

  void setFollows(List<Follow> follows) {
    _follows = follows;
    notifyListeners();
  }
}
