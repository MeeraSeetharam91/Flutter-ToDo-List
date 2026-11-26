class TodoItem {
  final String id;
  final String categoryId;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final double? progress;
  final bool isCompleted;
  final DateTime createdAt;

  const TodoItem({
    required this.id,
    required this.categoryId,
    required this.title,
    this.description,
    this.dueDate,
    this.progress,
    this.isCompleted = false,
    required this.createdAt,
  });

  TodoItem copyWith({
    String? id,
    String? categoryId,
    String? title,
    String? description,
    DateTime? dueDate,
    double? progress,
    bool? isCompleted,
    DateTime? createdAt,
    bool clearDescription = false,
    bool clearDueDate = false,
    bool clearProgress = false,
  }) {
    return TodoItem(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      description: clearDescription ? null : (description ?? this.description),
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      progress: clearProgress ? null : (progress ?? this.progress),
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'title': title,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
      'progress': progress,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      progress: (json['progress'] as num?)?.toDouble(),
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          categoryId == other.categoryId &&
          title == other.title &&
          description == other.description &&
          dueDate == other.dueDate &&
          progress == other.progress &&
          isCompleted == other.isCompleted &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
        id,
        categoryId,
        title,
        description,
        dueDate,
        progress,
        isCompleted,
        createdAt,
      );

  @override
  String toString() =>
      'TodoItem(id: $id, title: $title, completed: $isCompleted)';
}
