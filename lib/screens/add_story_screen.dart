import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart';

import '../models/category_model.dart';
import '../providers/story_provider.dart';
import '../providers/category_provider.dart';
import '../providers/user_provider.dart';
import '../services/pocketbase_client.dart';
import 'edit_story_screen.dart';

class AddStoryScreen extends StatefulWidget {
  const AddStoryScreen({super.key});

  @override
  State<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends State<AddStoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  File? _imageFile;
  final List<Category> _selectedCategories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    context.read<CategoryProvider>().fetchCategories();
    context.read<StoryProvider>().loadStories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  Widget _buildSelectedCategoriesChips(List<Category> categories,
      Set<String> tempSelectedIds, Function setModalState) {
    final selectedCategories =
        categories.where((c) => tempSelectedIds.contains(c.id)).toList();

    if (selectedCategories.isEmpty) {
      return const Text(
        'Chưa chọn thể loại',
        style: TextStyle(color: Colors.grey),
      );
    }

    return SizedBox(
      height: 45,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: selectedCategories
                .take(3)
                .map((c) => Chip(
                      label: Text(c.name),
                      onDeleted: () {
                        setModalState(() {
                          tempSelectedIds.remove(c.id);
                        });
                      },
                    ))
                .toList(),
          ),
          if (selectedCategories.length > 3)
            const Padding(
              padding: EdgeInsets.only(left: 8.0),
              child: Text(
                "...",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  void _showCategorySelection() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        final categoryProvider =
            Provider.of<CategoryProvider>(context, listen: false);
        final categories = categoryProvider.categories;

        Set<String> tempSelectedIds =
            _selectedCategories.map((c) => c.id).toSet();

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Chọn thể loại',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  _buildSelectedCategoriesChips(
                      categories, tempSelectedIds, setModalState),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 300,
                    child: ListView.builder(
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final isSelected =
                            tempSelectedIds.contains(category.id);

                        return CheckboxListTile(
                          title: Text(category.name),
                          value: isSelected,
                          onChanged: (bool? value) {
                            setModalState(() {
                              if (value == true) {
                                tempSelectedIds.add(category.id);
                              } else {
                                tempSelectedIds.remove(category.id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedCategories.clear();
                        _selectedCategories.addAll(
                          categories
                              .where((c) => tempSelectedIds.contains(c.id)),
                        );
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('Xác nhận'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submitStory() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ảnh bìa')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final storyProvider = context.read<StoryProvider>();

    final errorMessage = await storyProvider.addStory(
      title: _titleController.text,
      description: _descriptionController.text,
      categories: _selectedCategories,
      imageFile: _imageFile!,
      context: context,
    );

    setState(() => _isLoading = false);

    if (errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng truyện thành công')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<CategoryProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Đăng truyện mới')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Tên truyện',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Vui lòng nhập tên truyện' : null,
                    ),
                    const SizedBox(height: 16),

                    // Chọn ảnh bìa
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                          image: _imageFile != null
                              ? DecorationImage(
                                  image: FileImage(_imageFile!),
                                  fit: BoxFit.cover)
                              : null,
                        ),
                        child: _imageFile == null
                            ? const Center(
                                child: Text('Chọn ảnh bìa',
                                    style: TextStyle(color: Colors.grey)),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Chọn thể loại
                    GestureDetector(
                      onTap: _showCategorySelection,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Thể loại",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            if (_selectedCategories.isEmpty)
                              const Text(
                                'Chọn thể loại',
                                style: TextStyle(color: Colors.grey),
                              )
                            else
                              SizedBox(
                                height: 45,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    Wrap(
                                      spacing: 8.0,
                                      runSpacing: 8.0,
                                      children: _selectedCategories
                                          .map((c) => Chip(
                                                label: Text(c.name),
                                                onDeleted: () {
                                                  setState(() {
                                                    _selectedCategories
                                                        .remove(c);
                                                  });
                                                },
                                              ))
                                          .toList(),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Mô tả truyện',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 5,
                    ),
                    const SizedBox(height: 24),

                    ElevatedButton(
                      onPressed: _submitStory,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        textStyle: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      child: const Text('Đăng truyện'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
