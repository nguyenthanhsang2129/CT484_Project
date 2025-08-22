// edit_chapter_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chapter_model.dart';
import '../providers/chapter_provider.dart';

class EditChapterScreen extends StatefulWidget {
  final Chapter chapter;

  const EditChapterScreen({super.key, required this.chapter});

  @override
  State<EditChapterScreen> createState() => _EditChapterScreenState();
}

class _EditChapterScreenState extends State<EditChapterScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _fullContentController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.chapter.title);
    _contentController = TextEditingController(text: widget.chapter.content);
    _fullContentController =
        TextEditingController(text: widget.chapter.fullContent);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _fullContentController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tiêu đề chương')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final chapterProvider =
        Provider.of<ChapterProvider>(context, listen: false);

    final updatedChapter = widget.chapter.copyWith(
      title: _titleController.text,
      content: _contentController.text,
      fullContent: _fullContentController.text,
      updated: DateTime.now(),
    );

    try {
      await chapterProvider.updateChapter(updatedChapter);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật chương thành công')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi cập nhật chương: $e')),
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
        'Chỉnh sửa chương',
      )
          // automaticallyImplyLeading: false,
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
                      labelText: 'Nội dung chương',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nút Lưu
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue, // Màu nền xanh
                        foregroundColor: Colors.white, // Chữ màu trắng
                      ),
                      child: const Text(
                        'Lưu',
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
