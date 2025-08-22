import 'package:flutter/foundation.dart';
import '../models/chapter_model.dart';
import '../services/chapter_service.dart';

class ChapterProvider with ChangeNotifier {
  final ChapterService _chapterService = ChapterService();
  final List<Chapter> _chapters = [];

  List<Chapter> get allChapters => [..._chapters];

  Chapter? findById(String id) {
    try {
      return _chapters.firstWhere((chapter) => chapter.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addChapter(Chapter chapter) async {
    try {
      final newChapter = await _chapterService.addChapter(chapter);
      _chapters.add(newChapter);
      notifyListeners();
    } catch (e) {
      throw Exception('Lỗi khi thêm chương: $e');
    }
  }

  Future<void> updateChapter(Chapter updatedChapter) async {
    try {
      final chapter = await _chapterService.updateChapter(updatedChapter);
      final index = _chapters.indexWhere((c) => c.id == chapter.id);
      if (index >= 0) {
        _chapters[index] = chapter;
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Lỗi khi cập nhật chương: $e');
    }
  }

  Future<void> deleteChapter(String chapterId) async {
    try {
      await _chapterService.deleteChapter(chapterId);
      _chapters.removeWhere((chapter) => chapter.id == chapterId);
      notifyListeners();
    } catch (e) {
      throw Exception('Lỗi khi xóa chương: $e');
    }
  }
}
