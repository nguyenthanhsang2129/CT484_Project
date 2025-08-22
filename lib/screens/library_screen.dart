import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/story_model.dart';
import '../providers/auth_provider.dart';
import '../providers/follow_provider.dart';
import '../providers/story_provider.dart';
import '../providers/user_provider.dart';
import 'story_detail_screen.dart';
import 'story_detail_user_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _selectedOption = 'Truyện yêu thích';
  final List<String> _options = [
    'Truyện yêu thích',
    'Truyện theo dõi',
    'Truyện đọc sau',
    'Truyện đã đăng',
  ];

  late Future<void> _fetchData;

  @override
  void initState() {
    super.initState();
    _fetchData = _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    final followProvider = context.read<FollowProvider>();
    final storyProvider = context.read<StoryProvider>();

    await authProvider.tryAutoLogin();
    final userId = authProvider.user?.id;

    if (userId != null) {
      await userProvider.fetchUserById(userId);
      await followProvider.loadFollows(userId);
      storyProvider.updateCurrentUserId(userId);
      storyProvider.syncFollows(followProvider.follows);
    } else {
      print("⚠️ Không có userId, người dùng chưa đăng nhập.");
    }

    await storyProvider.loadStories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Thư viện',
        ),
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder(
        future: _fetchData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final storyProvider = Provider.of<StoryProvider>(context);
          List<Story> displayedStories = [];

          switch (_selectedOption) {
            case 'Truyện yêu thích':
              displayedStories = storyProvider.favoriteStories;
              break;
            case 'Truyện theo dõi':
              displayedStories = storyProvider.followedStories;
              break;
            case 'Truyện đọc sau':
              displayedStories = storyProvider.readLaterStories;
              break;
            case 'Truyện đã đăng':
              displayedStories = storyProvider.myStories;
              break;
            default:
              displayedStories = storyProvider.allStories;
          }

          return Column(
            children: [
              _buildDropdown(),
              Expanded(child: _buildStoryGrid(displayedStories)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDropdown() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: MenuAnchor(
        builder:
            (BuildContext context, MenuController controller, Widget? child) {
          return GestureDetector(
            onTap: () {
              if (controller.isOpen) {
                controller.close();
              } else {
                controller.open();
              }
            },
            child: Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              decoration: BoxDecoration(
                border: Border.all(
                    color: Theme.of(context).primaryColor, width: 1.5),
                borderRadius: BorderRadius.circular(10),
                color: Theme.of(context).cardColor,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedOption,
                  ),
                  Icon(Icons.arrow_drop_down,
                      color: Theme.of(context).primaryColor),
                ],
              ),
            ),
          );
        },
        menuChildren: _options.map((option) {
          return MenuItemButton(
            onPressed: () {
              setState(() {
                _selectedOption = option;
              });
            },
            child: Text(option),
          );
        }).toList(),
        style: MenuStyle(
          backgroundColor: WidgetStateProperty.all(Theme.of(context).cardColor),
          shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          elevation: WidgetStateProperty.all(4),
        ),
      ),
    );
  }

  Widget _buildStoryGrid(List<Story> followedStories) {
    if (followedStories.isEmpty) {
      return const Center(
          child: Text('Chưa có truyện nào trong danh sách này'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: followedStories.length,
      itemBuilder: (context, index) {
        final story = followedStories[index];
        return _buildStoryCard(story);
      },
    );
  }

  Widget _buildStoryCard(Story story) {
    final userProvider = Provider.of<UserProvider>(context);
    final currentUserId = userProvider.currentUser?.id;
    final storyProvider = Provider.of<StoryProvider>(context, listen: false);

    return GestureDetector(
      onTap: () async {
        if (_selectedOption == 'Truyện đã đăng' &&
            story.authorId == currentUserId) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      StoryDetailUserScreen(storyId: story.id))).then((_) {
            setState(() {
              _fetchData = _loadData();
            });
          });
        } else {
          await storyProvider.incrementViewCount(story.id);
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      StoryDetailScreen(storyId: story.id))).then((_) {
            setState(() {
              _fetchData = _loadData();
            });
          });
        }
      },
      child: Card(
        elevation: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(10)),
                child: story.coverImage.isNotEmpty &&
                        story.coverImage.startsWith('http')
                    ? Image.network(
                        story.coverImage,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[300],
                          child:
                              const Icon(Icons.image_not_supported, size: 50),
                        ),
                      )
                    : Container(
                        width: double.infinity,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported, size: 50),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                story.title,
                style: Theme.of(context).textTheme.bodyLarge,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                story.authorName,
                style: Theme.of(context).textTheme.bodyMedium,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
