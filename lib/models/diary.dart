class Diary {
  final int? id;
  final String deviceId;
  final String diaryDate; // YYYY-MM-DD
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  Diary({
    this.id,
    required this.deviceId,
    required this.diaryDate,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'deviceId': deviceId,
      'diaryDate': diaryDate,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Diary.fromMap(Map<String, dynamic> map) {
    return Diary(
      id: map['id'] as int?,
      deviceId: map['deviceId'] as String,
      diaryDate: map['diaryDate'] as String,
      content: map['content'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Diary copyWith({
    int? id,
    String? deviceId,
    String? diaryDate,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Diary(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      diaryDate: diaryDate ?? this.diaryDate,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
