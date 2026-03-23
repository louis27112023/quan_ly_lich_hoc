/// Study session model for Pomodoro timer
class StudySession {
  final int? id;
  final int? scheduleId;
  final String subjectName;
  final DateTime startTime;
  final DateTime endTime;
  final int durationMinutes;
  final SessionType type;
  final String userId; // Firebase UID

  StudySession({
    this.id,
    this.scheduleId,
    required this.subjectName,
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
    required this.type,
    this.userId = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'scheduleId': scheduleId,
      'subjectName': subjectName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'type': type.name,
      'userId': userId,
    };
  }

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'],
      scheduleId: map['scheduleId'],
      subjectName: map['subjectName'] ?? '',
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      durationMinutes: map['durationMinutes'] ?? 0,
      type: SessionType.fromString(map['type'] ?? 'focus'),
      userId: map['userId'] ?? '',
    );
  }
}

enum SessionType {
  focus('Tập trung', 25),
  shortBreak('Nghỉ ngắn', 5),
  longBreak('Nghỉ dài', 15);

  final String displayName;
  final int defaultMinutes;
  const SessionType(this.displayName, this.defaultMinutes);

  static SessionType fromString(String value) {
    return SessionType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SessionType.focus,
    );
  }
}
