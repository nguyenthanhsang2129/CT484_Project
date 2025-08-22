import '../models/follow_model.dart';
import 'pocketbase_client.dart';

class FollowService {
  Future<List<Follow>> getAllFollows() async {
    final pb = await getPocketbaseInstance();
    final records = await pb.collection('follows').getFullList();
    return records.map((record) => Follow.fromJson(record.toJson())).toList();
  }

  Future<List<Follow>> getUserFollows(String userId) async {
    final pb = await getPocketbaseInstance();
    final filter = 'userId="$userId"';

    final records = await pb.collection('follows').getFullList(filter: filter);
    return records.map((record) => Follow.fromJson(record.toJson())).toList();
  }

  Future<Follow> addFollow(Follow follow) async {
    final pb = await getPocketbaseInstance();
    final record = await pb.collection('follows').create(body: follow.toJson());
    return Follow.fromJson(record.toJson());
  }

  Future<void> deleteFollow(String followId) async {
    final pb = await getPocketbaseInstance();
    await pb.collection('follows').delete(followId);
  }

  Future<bool> isFollowing(String userId, String storyId, String type) async {
    final pb = await getPocketbaseInstance();
    final filter = 'userId="$userId" && storyId="$storyId" && type="$type"';

    final records = await pb.collection('follows').getFullList(filter: filter);
    return records.isNotEmpty;
  }

  Future<void> toggleFollow(String userId, String storyId, String type) async {
    final pb = await getPocketbaseInstance();
    final filter = 'userId="$userId" && storyId="$storyId" && type="$type"';

    final records = await pb.collection('follows').getFullList(filter: filter);

    if (records.isNotEmpty) {
      await pb.collection('follows').delete(records.first.id);
    } else {
      final newFollow = Follow(
        id: '',
        userId: userId,
        storyId: storyId,
        type: type,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await pb.collection('follows').create(body: newFollow.toJson());
    }
  }
}
