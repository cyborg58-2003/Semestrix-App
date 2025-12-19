class Quiz {
  String id;
  String subject;
  String title;
  DateTime deadline;
  String description;
  bool isCompleted;

  Quiz({
    required this.id,
    required this.subject,
    required this.title,
    required this.deadline,
    required this.description,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject': subject,
      'title': title,
      'deadline': deadline.toIso8601String(),
      'description': description,
      'isCompleted': isCompleted,
    };
  }

  factory Quiz.fromMap(Map<String, dynamic> map) {
    return Quiz(
      id: map['id'] ?? '',
      subject: map['subject'] ?? '',
      title: map['title'] ?? '',
      deadline: DateTime.parse(map['deadline']),
      description: map['description'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}