/// Exam model for countdown feature
class Exam {
  final int? id;
  final String subjectName;
  final String examDate; // dd/MM/yyyy
  final String examTime; // HH:mm
  final String? location;
  final String? notes;
  final ExamType type;
  final String userId; // Firebase UID

  Exam({
    this.id,
    required this.subjectName,
    required this.examDate,
    required this.examTime,
    this.location,
    this.notes,
    this.type = ExamType.midterm,
    this.userId = '',
  });

  /// Parse date and time to DateTime
  DateTime get dateTime {
    try {
      final dateParts = examDate.split('/');
      final timeParts = examTime.split(':');
      return DateTime(
        int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );
    } catch (e) {
      return DateTime.now();
    }
  }

  /// Time remaining until exam
  Duration get timeRemaining {
    final diff = dateTime.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Check if exam is in the past
  bool get isPast => dateTime.isBefore(DateTime.now());

  /// Urgency level (0-3): 0=past, 1=urgent(<3d), 2=soon(<7d), 3=normal
  int get urgencyLevel {
    if (isPast) return 0;
    final days = timeRemaining.inDays;
    if (days < 3) return 1;
    if (days < 7) return 2;
    return 3;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subjectName': subjectName,
      'examDate': examDate,
      'examTime': examTime,
      'location': location,
      'notes': notes,
      'type': type.name,
      'userId': userId,
    };
  }

  factory Exam.fromMap(Map<String, dynamic> map) {
    return Exam(
      id: map['id'],
      subjectName: map['subjectName'] ?? '',
      examDate: map['examDate'] ?? '',
      examTime: map['examTime'] ?? '',
      location: map['location'],
      notes: map['notes'],
      type: ExamType.fromString(map['type'] ?? 'midterm'),
      userId: map['userId'] ?? '',
    );
  }
}

enum ExamType {
  midterm('Giữa kỳ'),
  finalExam('Cuối kỳ'),
  quiz('Kiểm tra'),
  presentation('Thuyết trình'),
  other('Khác');

  final String displayName;
  const ExamType(this.displayName);

  static ExamType fromString(String value) {
    return ExamType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ExamType.other,
    );
  }
}
