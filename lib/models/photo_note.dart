class PhotoNote {
  final int? id;
  final String imagePath;
  final String caption;
  final DateTime createdAt;

  PhotoNote({
    this.id,
    required this.imagePath,
    required this.caption,
    required this.createdAt,
  });

  // SQLite ga saqlash uchun Map ga o'girish
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imagePath': imagePath,
      'caption': caption,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // SQLite dan o'qib olib obyektga o'girish
  factory PhotoNote.fromMap(Map<String, dynamic> map) {
    return PhotoNote(
      id: map['id'],
      imagePath: map['imagePath'],
      caption: map['caption'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  // Tahrirlash uchun nusxa
  PhotoNote copyWith({
    int? id,
    String? imagePath,
    String? caption,
    DateTime? createdAt,
  }) {
    return PhotoNote(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      caption: caption ?? this.caption,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}