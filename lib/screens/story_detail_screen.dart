import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/follow_provider.dart';
import '../providers/story_provider.dart';
import 'chapter_screen.dart';

class StoryDetailScreen extends StatefulWidget {
  final String storyId;

  const StoryDetailScreen({super.key, required this.storyId});

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  Future<void> _loadChapters() async {
    final storyProvider = Provider.of<StoryProvider>(context, listen: false);
    await storyProvider.loadChaptersForStory(widget.storyId);
  }

  @override
  void initState() {
    super.initState();
    final storyProvider = context.read<StoryProvider>();
    final followProvider = context.read<FollowProvider>();
    final userId = context.read<UserProvider>().currentUser?.id ?? '';

    storyProvider.loadStories();
    followProvider.loadFollows(userId);
    _loadChapters();
  }

  @override
  Widget build(BuildContext context) {
    final storyProvider = Provider.of<StoryProvider>(context);
    final followProvider = Provider.of<FollowProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final story = storyProvider.findById(widget.storyId);
    final userId = userProvider.currentUser?.id ?? '';

    if (story == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Thông tin truyện')),
        body: const Center(child: Text('Không tìm thấy truyện')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(story.title),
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
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 450,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          border: Border.all(color: Colors.grey[400]!),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_not_supported,
                              size: 80,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Không thể tải ảnh',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : Container(
                    width: double.infinity,
                    height: 450,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image,
                          size: 80,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Chưa có ảnh bìa',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(story.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontSize: 35, fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text('Tác giả: ${story.authorName}',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.bold, fontSize: 20)),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 18,
                        height: 1.5,
                      ),
                  children: [
                    TextSpan(
                      text: 'Giới thiệu: ',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: story.description,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Thể Loại',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8.0,
                    children: story.categories.map((category) {
                      return Chip(
                        label: Text(category.name),
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(color: Colors.black, width: 1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await followProvider.toggleFollow(
                            userId, widget.storyId);
                        storyProvider.syncFollows(followProvider.follows);
                      },
                      icon: Icon(
                        followProvider.isFollowing(userId, widget.storyId)
                            ? Icons.notifications_off
                            : Icons.notifications,
                        color: Colors.white,
                      ),
                      label: Text(
                        followProvider.isFollowing(userId, widget.storyId)
                            ? 'Bỏ theo dõi'
                            : 'Theo dõi',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await followProvider.toggleFavorite(
                            userId, widget.storyId);
                        storyProvider.syncFollows(followProvider.follows);
                      },
                      icon: Icon(
                        followProvider.isFavorite(userId, widget.storyId)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.white,
                      ),
                      label: Text(
                        followProvider.isFavorite(userId, widget.storyId)
                            ? 'Bỏ yêu thích'
                            : 'Yêu thích',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style:
                          ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await followProvider.toggleReadLater(
                            userId, widget.storyId);
                        storyProvider.syncFollows(followProvider.follows);
                      },
                      icon: Icon(
                        followProvider.isReadLater(userId, widget.storyId)
                            ? Icons.bookmark_remove
                            : Icons.bookmark,
                        color: Colors.white,
                      ),
                      label: Text(
                        followProvider.isReadLater(userId, widget.storyId)
                            ? 'Bỏ đọc sau'
                            : 'Đọc sau',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Danh sách chương',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            story.chapters.isEmpty
                ? const Center(
                    child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('Chưa có chương nào cho truyện này')))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: story.chapters.length,
                    itemBuilder: (context, index) {
                      final sortedChapters = List.from(story.chapters)
                        ..sort((a, b) => b.updated.compareTo(a.updated));
                      final chapter = sortedChapters[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 4.0),
                        child: Card(
                          elevation: 2,
                          child: ListTile(
                            title: Text(chapter.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    )),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                chapter.content.length > 150
                                    ? '${chapter.content.substring(0, 150)}...'
                                    : chapter.content,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            trailing:
                                const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        ChapterScreen(chapterId: chapter.id)),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
