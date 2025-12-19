class Task {
  String id;
  String title;
  String description;
  DateTime? deadline;
  bool isCompleted;
  String category;

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.deadline,
    this.isCompleted = false,
    this.category = 'personal',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'deadline': deadline?.toIso8601String(),
      'isCompleted': isCompleted,
      'category': category,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      deadline: map['deadline'] != null ? DateTime.parse(map['deadline']) : null,
      isCompleted: map['isCompleted'] ?? false,
      category: map['category'] ?? 'personal',
    );
  }
}