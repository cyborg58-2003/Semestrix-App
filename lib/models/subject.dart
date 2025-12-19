class Subject {
  String id;
  String name;
  String code;
  String teacher;
  String color;
  int credits;

  Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.teacher,
    required this.color,
    required this.credits,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'teacher': teacher,
      'color': color,
      'credits': credits,
    };
  }

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      teacher: map['teacher'] ?? '',
      color: map['color'] ?? 'FF6200EE',
      credits: map['credits'] ?? 3,
    );
  }
}