import 'package:ct484_project/providers/chapter_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';
import '../providers/theme_provider.dart';
import 'add_chapter_screen.dart';
import 'edit_chapter_screen.dart';
import 'edit_story_screen.dart';

class StoryDetailUserScreen extends StatefulWidget {
  final String storyId;

  const StoryDetailUserScreen({super.key, required this.storyId});

  @override
  State<StoryDetailUserScreen> createState() => _StoryDetailUserScreenState();
}

class _StoryDetailUserScreenState extends State<StoryDetailUserScreen> {
  Future<void> _loadChapters() async {
    final storyProvider = Provider.of<StoryProvider>(context, listen: false);
    await storyProvider.loadChaptersForStory(widget.storyId);
  }

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  @override
  Widget build(BuildContext context) {
    final storyProvider = Provider.of<StoryProvider>(context);
    final chapterProvider = Provider.of<ChapterProvider>(context);
    final story = storyProvider.findById(widget.storyId);
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    if (story == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Quản lý truyện'),
        ),
        body: const Center(
          child: Text('Không tìm thấy truyện'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          story.title,
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.edit,
              color: isDarkMode ? Colors.blue : Colors.white,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditStoryScreen(story: story),
                ),
              ).then((_) {
                setState(() {}); // Cập nhật UI khi quay lại
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.delete, color: Colors.red),
            onPressed: () async {
              final confirm = await _showConfirmDialog(context, "Xóa truyện?",
                  "Bạn có chắc chắn muốn xóa truyện này không?");
              if (confirm) {
                storyProvider.deleteStory(story.id);
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            story.coverImage.isNotEmpty && story.coverImage.startsWith('http')
                ? Image.network(
                    story.coverImage,
                    width: double.infinity,
                    height: 450,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: double.infinity,
                      height: 450,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported, size: 100),
                    ),
                  )
                : Container(
                    width: double.infinity,
                    height: 450,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported, size: 100),
                  ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                story.title,
                style:
                    const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                'Tác giả: ${story.authorName}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Mô tả: ${story.description}',
                style: const TextStyle(fontSize: 18, color: Colors.black87),
                textAlign: TextAlign.justify,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Wrap(
                spacing: 8.0,
                children: story.categories.map((category) {
                  return Chip(label: Text(category.name));
                }).toList(),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                'Danh sách chương',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            story.chapters.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('Chưa có chương nào cho truyện này'),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: story.chapters.length,
                    itemBuilder: (context, index) {
                      final chapter = story.chapters[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 4.0),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: ListTile(
                            title: Text(
                              chapter.title,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 0.4),
                              child: Text(
                                chapter.content.length > 100
                                    ? '${chapter.content.substring(0, 100)}...'
                                    : chapter.content,
                                style: const TextStyle(color: Colors.black87),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.blue),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            EditChapterScreen(chapter: chapter),
                                      ),
                                    ).then((_) {
                                      _loadChapters();
                                    });
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () async {
                                    final confirm = await _showConfirmDialog(
                                        context,
                                        "Xóa chương?",
                                        "Bạn có chắc muốn xóa chương này không?");
                                    if (confirm) {
                                      await chapterProvider
                                          .deleteChapter(chapter.id);
                                      await storyProvider
                                          .loadChaptersForStory(widget.storyId);
                                      setState(() {});
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add, color: Colors.white, size: 22),
                label: const Text(
                  'Thêm chương mới',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddChapterScreen(storyId: story.id),
                    ),
                  ).then((_) {
                    _loadChapters();
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<bool> _showConfirmDialog(
      BuildContext context, String title, String content) async {
    return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(
                child: const Text("Hủy"),
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
              TextButton(
                child:
                    const Text("Xác nhận", style: TextStyle(color: Colors.red)),
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ) ??
        false;
  }
}
