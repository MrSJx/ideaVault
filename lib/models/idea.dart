class Idea {
  final String id;
  final String text;
  final DateTime createdAt;
  bool isCompleted;

  Idea({
    required this.id,
    required this.text,
    required this.createdAt,
    this.isCompleted = false,
  });

  Idea copyWith({
    String? id,
    String? text,
    DateTime? createdAt,
    bool? isCompleted,
  }) {
    return Idea(
      id: id ?? this.id,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory Idea.fromJson(Map<String, dynamic> json) => Idea(
        id: json['id'] as String,
        text: json['text'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}
