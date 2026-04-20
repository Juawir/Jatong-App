class Task {
  final int? id;
  final String title;
  final String? subtitle;
  final bool isCompleted;
  final String category; // 'pagi_siang' or 'malam'
  final String date; // yyyy-MM-dd format
  final String? createdAt;

  Task({
    this.id,
    required this.title,
    this.subtitle,
    this.isCompleted = false,
    required this.category,
    required this.date,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'is_completed': isCompleted ? 1 : 0,
      'category': category,
      'date': date,
      'created_at': createdAt,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String?,
      isCompleted: (map['is_completed'] as int) == 1,
      category: map['category'] as String,
      date: map['date'] as String,
      createdAt: map['created_at'] as String?,
    );
  }

  Task copyWith({
    int? id,
    String? title,
    String? subtitle,
    bool? isCompleted,
    String? category,
    String? date,
    String? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
