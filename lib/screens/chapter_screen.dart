import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chapter_provider.dart';
import '../providers/story_provider.dart';

class ChapterScreen extends StatelessWidget {
  final String chapterId;

  const ChapterScreen({super.key, required this.chapterId});

  @override
  Widget build(BuildContext context) {
    final chapter =
        Provider.of<StoryProvider>(context).findChapterById(chapterId);

    if (chapter == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chương không tồn tại')),
        body: const Center(child: Text('Không tìm thấy nội dung chương')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(chapter.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Text(
            chapter.fullContent, // Hiển thị nội dung chương
            style: const TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
