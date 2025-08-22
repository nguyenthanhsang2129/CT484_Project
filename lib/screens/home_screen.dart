import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';
import '../models/story_model.dart';
import 'story_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<StoryProvider>().loadStories();
  }

  @override
  Widget build(BuildContext context) {
    final storyProvider = Provider.of<StoryProvider>(context);

    final List<Story> topStories = List.from(storyProvider.stories)
      ..sort((a, b) => b.viewCount.compareTo(a.viewCount));
    if (topStories.length > 4) topStories.removeRange(4, topStories.length);

    final sortedStories = storyProvider.getStoriesByUpdateTime();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trang Chủ',
          // style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        automaticallyImplyLeading: false,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Colors.orange, size: 28),
                      const SizedBox(width: 8),
                      Text('Truyện Nổi Bật',
                          style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: PageView.builder(
                    itemCount: topStories.length,
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final story = topStories[index];
                      return _buildFullScreenStoryCard(context, story);
                    },
                  ),
                ),
              ],
            ),
          ),
          SliverAppBar(
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            title: Row(
              children: [
                Icon(Icons.fiber_new, color: Colors.blue, size: 35),
                const SizedBox(width: 8),
                Text(
                  'Truyện Mới Cập Nhật',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            elevation: 2,
            toolbarHeight: 60,
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final story = sortedStories[index];
                return _buildUpdatedStoryItem(context, story);
              },
              childCount: sortedStories.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullScreenStoryCard(BuildContext context, Story story) {
    return GestureDetector(
      onTap: () async {
        final storyProvider =
            Provider.of<StoryProvider>(context, listen: false);
        try {
          await storyProvider.incrementViewCount(story.id);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StoryDetailScreen(storyId: story.id),
            ),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Không thể tăng lượt xem: $e')),
          );
        }
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: story.coverImage.isNotEmpty &&
                    story.coverImage.startsWith('http')
                ? Image.network(
                    story.coverImage,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Theme.of(context).cardColor,
                      child: const Icon(Icons.image_not_supported, size: 100),
                    ),
                  )
                : Container(
                    color: Theme.of(context).cardColor,
                    child: const Icon(Icons.image_not_supported, size: 100),
                  ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  "Tác giả: ${story.authorName}",
                  style: const TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () async {
                    final storyProvider =
                        Provider.of<StoryProvider>(context, listen: false);
                    try {
                      await storyProvider.incrementViewCount(story.id);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              StoryDetailScreen(storyId: story.id),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Không thể tăng lượt xem: $e')),
                      );
                    }
                  },
                  child: const Text("Đọc ngay"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdatedStoryItem(BuildContext context, Story story) {
    final storyProvider = Provider.of<StoryProvider>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Card(
        elevation: 3,
        child: ListTile(
          contentPadding: const EdgeInsets.all(8.0),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: story.coverImage.isNotEmpty &&
                    story.coverImage.startsWith('http')
                ? Image.network(
                    story.coverImage,
                    width: 60,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 60,
                      height: 80,
                      color: Theme.of(context).cardColor,
                      child: const Icon(Icons.image_not_supported, size: 40),
                    ),
                  )
                : Container(
                    width: 60,
                    height: 80,
                    color: Theme.of(context).cardColor,
                    child: const Icon(Icons.image_not_supported, size: 40),
                  ),
          ),
          title: Text(
            story.title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Chapter mới: ${story.chapters.isNotEmpty ? (story.chapters..sort((a, b) => b.updated.compareTo(a.updated))).first.title : 'Chưa có chương'}",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.blue[800]),
              ),
              Text(
                "Tác giả: ${story.authorName}",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          onTap: () async {
            try {
              await storyProvider.incrementViewCount(story.id);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StoryDetailScreen(storyId: story.id),
                ),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Không thể tăng lượt xem: $e')),
              );
            }
          },
        ),
      ),
    );
  }
}
