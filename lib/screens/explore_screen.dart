import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';
import '../providers/category_provider.dart';
import '../models/story_model.dart';
import 'story_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  _ExploreScreenState createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String selectedCategory = 'Tất cả';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<CategoryProvider>().fetchCategories();
    context.read<StoryProvider>().loadStories();
  }

  @override
  Widget build(BuildContext context) {
    final storyProvider = Provider.of<StoryProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);

    List<String> categoryNames = ['Tất cả'];
    categoryNames.addAll(categoryProvider.categoryNames);

    List<Story> filteredStories =
        storyProvider.getFilteredStories(selectedCategory, searchQuery);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Khám phá',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          _buildCategoryDropdown(categoryNames),
          _buildStoryList(filteredStories),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        decoration: const InputDecoration(
          hintText: 'Tìm kiếm truyện...',
          prefixIcon: Icon(Icons.search),
        ),
        onChanged: (query) {
          setState(() {
            searchQuery = query;
          });
        },
      ),
    );
  }

  Widget _buildCategoryDropdown(List<String> categoryNames) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          value: selectedCategory,
          isExpanded: true,
          items: categoryNames.map((String category) {
            return DropdownMenuItem<String>(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                selectedCategory = newValue;
              });
            }
          },
          buttonStyleData: ButtonStyleData(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border:
                  Border.all(color: Theme.of(context).primaryColor, width: 1.5),
              color: Theme.of(context).cardColor,
            ),
          ),
          iconStyleData: IconStyleData(
            icon: Icon(Icons.arrow_drop_down,
                color: Theme.of(context).primaryColor),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Theme.of(context).cardColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStoryList(List<Story> stories) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: stories.isEmpty
            ? const Center(child: Text('Không có truyện nào!'))
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.7,
                ),
                itemCount: stories.length,
                itemBuilder: (context, index) {
                  final story = stories[index];
                  return _buildStoryCard(story);
                },
              ),
      ),
    );
  }

  Widget _buildStoryCard(Story story) {
    final storyProvider = Provider.of<StoryProvider>(context, listen: false);

    return GestureDetector(
      onTap: () async {
        await storyProvider.incrementViewCount(story.id);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StoryDetailScreen(storyId: story.id),
          ),
        );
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
                              const Icon(Icons.image_not_supported, size: 70),
                        ),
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
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.grey.shade500),
                            ),
                          ],
                        ),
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
