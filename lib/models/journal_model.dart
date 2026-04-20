class Journal {
  final int? id;
  final String title;
  final String content;
  final String date; // yyyy-MM-dd format
  final int? week;
  final String? createdAt;

  Journal({
    this.id,
    required this.title,
    required this.content,
    required this.date,
    this.week,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date,
      'week': week,
      'created_at': createdAt,
    };
  }

  factory Journal.fromMap(Map<String, dynamic> map) {
    return Journal(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      date: map['date'] as String,
      week: map['week'] as int?,
      createdAt: map['created_at'] as String?,
    );
  }

  Journal copyWith({
    int? id,
    String? title,
    String? content,
    String? date,
    int? week,
    String? createdAt,
  }) {
    return Journal(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      date: date ?? this.date,
      week: week ?? this.week,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
