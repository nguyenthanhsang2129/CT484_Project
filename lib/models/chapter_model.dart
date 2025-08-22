class Chapter {
  final String id;
  final String storyId; // Thêm storyId vào danh sách thuộc tính
  final String title;
  final String content;
  final String fullContent;
  final DateTime created;
  final DateTime updated;

  Chapter({
    required this.id,
    required this.storyId, // Thêm storyId vào constructor
    required this.title,
    required this.content,
    required this.fullContent,
    required this.created,
    required this.updated,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] ?? '',
      storyId: json['storyId'] ?? '', // Thêm storyId vào fromJson
      title: json['title'] ?? 'No Title',
      content: json['content'] ?? '',
      fullContent: json['fullContent'] ?? '',
      created: DateTime.tryParse(json['created'] ?? '') ?? DateTime.now(),
      updated: DateTime.tryParse(json['updated'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'storyId': storyId, // Thêm storyId vào toJson
      'title': title,
      'content': content,
      'fullContent': fullContent,
      'created': created.toIso8601String(),
      'updated': updated.toIso8601String(),
    };
  }

  Chapter copyWith({
    String? id,
    String? storyId,
    String? title,
    String? content,
    String? fullContent, // Thêm fullContent vào copyWith để đồng bộ
    DateTime? created,
    DateTime? updated,
  }) {
    return Chapter(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      title: title ?? this.title,
      content: content ?? this.content,
      fullContent: fullContent ?? this.fullContent,
      created: created ?? this.created,
      updated: updated ?? this.updated,
    );
  }
}
