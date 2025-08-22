class Follow {
  final String id;
  final String userId;
  final String storyId;
  final String type;
  final DateTime createdAt;
  final DateTime updatedAt;

  Follow({
    required this.id,
    required this.userId,
    required this.storyId,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Follow.fromJson(Map<String, dynamic> json) {
    return Follow(
      id: json['id'] ?? '',
      userId: json['userId'].toString(),
      storyId: json['storyId'].toString(),
      type: json['type'],
      createdAt: json['created'] != null
          ? DateTime.parse(json['created'])
          : DateTime.now(),
      updatedAt: json['updated'] != null
          ? DateTime.parse(json['updated'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'storyId': storyId,
      'type': type,
      'created': createdAt.toIso8601String(),
      'updated': updatedAt.toIso8601String(),
    };
  }

  Follow copyWith({
    String? id,
    String? userId,
    String? storyId,
    String? type,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Follow(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      storyId: storyId ?? this.storyId,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// ✅ So sánh Follow dựa trên userId, storyId và type
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Follow &&
        other.userId == userId &&
        other.storyId == storyId &&
        other.type == type;
  }
}
