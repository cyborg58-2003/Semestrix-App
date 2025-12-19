class Assignment {
  String id;
  String subject;
  String title;
  DateTime deadline;
  String description;
  bool isCompleted;
  String priority;

  Assignment({
    required this.id,
    required this.subject,
    required this.title,
    required this.deadline,
    required this.description,
    this.isCompleted = false,
    this.priority = 'medium',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject': subject,
      'title': title,
      'deadline': deadline.toIso8601String(),
      'description': description,
      'isCompleted': isCompleted,
      'priority': priority,
    };
  }

  factory Assignment.fromMap(Map<String, dynamic> map) {
    return Assignment(
      id: map['id'] ?? '',
      subject: map['subject'] ?? '',
      title: map['title'] ?? '',
      deadline: DateTime.parse(map['deadline']),
      description: map['description'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      priority: map['priority'] ?? 'medium',
    );
  }
}