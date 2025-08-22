import 'package:ct484_project/models/chapter_model.dart';
import 'package:ct484_project/models/category_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Story {
  final String id;
  final String title;
  final String authorId;
  final String authorName;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  late final String coverImage;
  final List<Chapter> chapters;
  final List<Category> categories;
  int viewCount;
  bool isFavorite;
  bool isReadLater;
  bool isFollowed;

  Story({
    required this.id,
    required this.title,
    required this.authorId,
    required this.authorName,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.coverImage,
    required this.viewCount,
    this.categories = const [],
    this.chapters = const [],
    this.isFavorite = false,
    this.isReadLater = false,
    this.isFollowed = false,
  });

  /// **Chuyển từ JSON sang Object**
  factory Story.fromJson(Map<String, dynamic> json) {
    final author = json['expand']?['author'];

    // Base URL của PocketBase
    String baseUrl = dotenv.env['POCKETBASE_URL'] ?? 'http://localhost:8090';

    String? image = json['corverImage'];
    String coverImage = (image != null && image.isNotEmpty)
        ? "$baseUrl/api/files/stories/${json['id']}/$image"
        : "";

    List<Category> categories = [];
    if (json['expand']?['categories'] != null) {
      if (json['expand']?['categories'] is List) {
        categories = (json['expand']?['categories'] as List)
            .map((c) => Category.fromJson(c))
            .toList();
      }
    }

    List<Chapter> chapters = [];
    if (json['expand']?['chapters'] != null) {
      if (json['expand']?['chapters'] is List) {
        chapters = (json['expand']?['chapters'] as List)
            .map((c) => Chapter.fromJson(c))
            .toList();
      }
    }

    return Story(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      authorId: author != null ? author['id'] : json['authorId'],
      authorName:
          author != null ? author['fullName'] : json['authorName'] ?? 'Ẩn danh',
      description: json['description'] ?? '',
      createdAt: DateTime.parse(json['created']),
      updatedAt: DateTime.parse(json['updated']),
      coverImage: coverImage,
      viewCount: json['viewCount'] ?? 0,
      categories: categories,
      chapters: chapters,

      /// **Lấy dữ liệu trạng thái từ JSON (nếu có)**
      isFavorite: json['isFavorite'] ?? false,
      isReadLater: json['isReadLater'] ?? false,
      isFollowed: json['isFollowed'] ?? false,
    );
  }

  /// **Chuyển từ Object sang JSON để lưu vào DB**
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': authorId,
      'description': description,
      'corverImage': coverImage,
      'categories': categories.map((category) => category.toJson()).toList(),
      'chapters': chapters.map((chapter) => chapter.toJson()).toList(),
      'viewCount': viewCount,
      'isFavorite': isFavorite,
      'isReadLater': isReadLater,
      'isFollowed': isFollowed,
    };
  }

  /// **Sao chép Story với giá trị mới**
  Story copyWith({
    String? id,
    String? title,
    String? authorId,
    String? authorName,
    String? description,
    String? coverImage,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? viewCount,
    List<Chapter>? chapters,
    List<Category>? categories,
    bool? isFavorite,
    bool? isReadLater,
    bool? isFollowed,
  }) {
    return Story(
      id: id ?? this.id,
      title: title ?? this.title,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      coverImage: coverImage ?? this.coverImage,
      viewCount: viewCount ?? this.viewCount,
      chapters: chapters ?? this.chapters,
      categories: categories ?? this.categories,
      isFavorite: isFavorite ?? this.isFavorite,
      isReadLater: isReadLater ?? this.isReadLater,
      isFollowed: isFollowed ?? this.isFollowed,
    );
  }
}
