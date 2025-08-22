// add_chapter_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chapter_model.dart';
import '../providers/chapter_provider.dart';

class AddChapterScreen extends StatefulWidget {
  final String storyId;

  const AddChapterScreen({super.key, required this.storyId});

  @override
  State<AddChapterScreen> createState() => _AddChapterScreenState();
}

class _AddChapterScreenState extends State<AddChapterScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _fullContentController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
    _fullContentController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _fullContentController.dispose();
    super.dispose();
  }

  Future<void> _addChapter() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tiêu đề chương')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final chapterProvider =
        Provider.of<ChapterProvider>(context, listen: false);

    final newChapter = Chapter(
      id: '', // Server sẽ tạo ID
      storyId: widget.storyId,
      title: _titleController.text,
      content: _contentController.text,
      fullContent: _fullContentController.text,
      created: DateTime.now(),
      updated: DateTime.now(),
    );

    try {
      await chapterProvider.addChapter(newChapter);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thêm chương thành công')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi thêm chương: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Thêm chương mới',
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tiêu đề chương
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Tên chương',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nội dung ngắn (content)
                  TextField(
                    controller: _contentController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Tiêu đề chương',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nội dung đầy đủ (fullContent)
                  TextField(
                    controller: _fullContentController,
                    maxLines: 10,
                    decoration: const InputDecoration(
                      labelText: 'Nội dung',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nút Thêm
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _addChapter,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue, // Màu nền xanh
                        foregroundColor: Colors.white, // Chữ màu trắng
                      ),
                      child: const Text(
                        'Thêm',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
