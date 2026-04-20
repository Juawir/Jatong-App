class Agenda {
  final int? id;
  final String title;
  final String? description;
  final String date; // yyyy-MM-dd format
  final String? time; // HH:mm format
  final int color; // Color value as int
  final String? createdAt;

  Agenda({
    this.id,
    required this.title,
    this.description,
    required this.date,
    this.time,
    this.color = 0xFF2E6BC6,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date,
      'time': time,
      'color': color,
      'created_at': createdAt,
    };
  }

  factory Agenda.fromMap(Map<String, dynamic> map) {
    return Agenda(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      date: map['date'] as String,
      time: map['time'] as String?,
      color: map['color'] as int? ?? 0xFF2E6BC6,
      createdAt: map['created_at'] as String?,
    );
  }

  Agenda copyWith({
    int? id,
    String? title,
    String? description,
    String? date,
    String? time,
    int? color,
    String? createdAt,
  }) {
    return Agenda(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
