class Snap {
  final int? id;
  final String imagePath;
  final String? location;
  final String date; // yyyy-MM-dd format
  final String? createdAt;

  Snap({
    this.id,
    required this.imagePath,
    this.location,
    required this.date,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'image_path': imagePath,
      'location': location,
      'date': date,
      'created_at': createdAt,
    };
  }

  factory Snap.fromMap(Map<String, dynamic> map) {
    return Snap(
      id: map['id'] as int?,
      imagePath: map['image_path'] as String,
      location: map['location'] as String?,
      date: map['date'] as String,
      createdAt: map['created_at'] as String?,
    );
  }

  Snap copyWith({
    int? id,
    String? imagePath,
    String? location,
    String? date,
    String? createdAt,
  }) {
    return Snap(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      location: location ?? this.location,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
