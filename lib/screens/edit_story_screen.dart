import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/story_model.dart';
import '../providers/story_provider.dart';
import '../providers/category_provider.dart';

class EditStoryScreen extends StatefulWidget {
  final Story story;

  const EditStoryScreen({super.key, required this.story});

  @override
  State<EditStoryScreen> createState() => _EditStoryScreenState();
}

class _EditStoryScreenState extends State<EditStoryScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  File? _imageFile;
  List<Category> _selectedCategories = [];
  bool _isLoading = false;

  late Future<void> _fetchCategoriesFuture;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.story.title);
    _descriptionController =
        TextEditingController(text: widget.story.description);
    _selectedCategories = List.from(widget.story.categories);

    final categoryProvider =
        Provider.of<CategoryProvider>(context, listen: false);
    _fetchCategoriesFuture = categoryProvider.fetchCategories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Chọn ảnh từ thư viện
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  // Lưu các thay đổi
  Future<void> _saveChanges() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tiêu đề')),
      );
      return;
    }

    if (_selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ít nhất một thể loại')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final storyProvider = Provider.of<StoryProvider>(context, listen: false);
    final updatedStory = widget.story.copyWith(
      title: _titleController.text,
      description: _descriptionController.text,
      categories: _selectedCategories,
    );

    try {
      await storyProvider.updateStory(updatedStory, imageFile: _imageFile);
      await storyProvider.loadStories();
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật truyện thành công')),
      );
      Navigator.pop(context); // Quay lại màn hình trước
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi cập nhật truyện: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Chỉnh sửa chuyện',
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tiêu đề
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Tiêu đề',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Mô tả
                  TextField(
                    controller: _descriptionController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Mô tả',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Ảnh bìa
                  const Text(
                    'Ảnh bìa',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _imageFile != null
                          ? Image.file(_imageFile!, fit: BoxFit.cover)
                          : (widget.story.coverImage.isNotEmpty &&
                                  widget.story.coverImage.startsWith('http')
                              ? Image.network(
                                  widget.story.coverImage,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    color: Colors.grey[300],
                                    child: const Center(
                                        child: Text('Lỗi tải ảnh')),
                                  ),
                                )
                              : const Center(child: Text('Chọn ảnh bìa'))),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Danh sách thể loại
                  const Text(
                    'Thể loại',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  FutureBuilder<void>(
                    future: _fetchCategoriesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Text('Lỗi: ${snapshot.error}');
                      }
                      if (categoryProvider.categories.isEmpty) {
                        return const Text('Không có thể loại nào');
                      }
                      return SizedBox(
                        height:
                            300, // Giới hạn chiều cao để cuộn nếu danh sách dài
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: categoryProvider.categories.length,
                          itemBuilder: (context, index) {
                            final category = categoryProvider.categories[index];
                            final isSelected = _selectedCategories
                                .any((c) => c.id == category.id);
                            return CheckboxListTile(
                              title: Text(category.name),
                              value: isSelected,
                              onChanged: (bool? selected) {
                                setState(() {
                                  if (selected == true) {
                                    _selectedCategories.add(category);
                                  } else {
                                    _selectedCategories.removeWhere(
                                        (c) => c.id == category.id);
                                  }
                                });
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey,
                          ),
                          child: const Text('Hủy'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveChanges,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue),
                          child: const Text(
                            'Lưu',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
