// chapter_service.dart
import 'package:pocketbase/pocketbase.dart';
import '../models/chapter_model.dart';
import 'pocketbase_client.dart';

class ChapterService {
  Future<List<Chapter>> getChaptersByStory(String storyId) async {
    final pb = await getPocketbaseInstance();

    try {
      final result = await pb.collection('chapters').getFullList(
            filter: 'storyId="$storyId"',
            sort: '-created',
          );
      return result.map((record) => Chapter.fromJson(record.toJson())).toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách chương: ${e.toString()}');
    }
  }

  Future<void> deleteChapter(String chapterId) async {
    final pb = await getPocketbaseInstance();
    try {
      await pb.collection('chapters').delete(chapterId);
    } catch (e) {
      throw Exception('Lỗi khi xóa chương: ${e.toString()}');
    }
  }

  // Thêm chapter mới
  Future<Chapter> addChapter(Chapter chapter) async {
    final pb = await getPocketbaseInstance();
    try {
      final record = await pb.collection('chapters').create(
            body: chapter.toJson(),
          );
      return Chapter.fromJson(record.toJson());
    } catch (e) {
      throw Exception('Lỗi khi thêm chương: ${e.toString()}');
    }
  }

  // Cập nhật chapter
  Future<Chapter> updateChapter(Chapter chapter) async {
    final pb = await getPocketbaseInstance();
    try {
      final record = await pb.collection('chapters').update(
            chapter.id,
            body: chapter.toJson(),
          );
      return Chapter.fromJson(record.toJson());
    } catch (e) {
      throw Exception('Lỗi khi cập nhật chương: ${e.toString()}');
    }
  }
}
