class TimeSlot {
  String id;
  String day;
  String subject;
  String time;
  String room;
  String teacher;

  TimeSlot({
    required this.id,
    required this.day,
    required this.subject,
    required this.time,
    required this.room,
    required this.teacher,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'day': day,
      'subject': subject,
      'time': time,
      'room': room,
      'teacher': teacher,
    };
  }

  factory TimeSlot.fromMap(Map<String, dynamic> map) {
    return TimeSlot(
      id: map['id'] ?? '',
      day: map['day'] ?? '',
      subject: map['subject'] ?? '',
      time: map['time'] ?? '',
      room: map['room'] ?? '',
      teacher: map['teacher'] ?? '',
    );
  }
}