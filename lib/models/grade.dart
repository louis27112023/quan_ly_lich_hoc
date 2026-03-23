/// Grade model for GPA tracking
class Grade {
  final int? id;
  final String subjectName;
  final double score;
  final double maxScore;
  final GradeType type;
  final String date;
  final double weight; // Trọng số (0.0 - 1.0)
  final String? note;
  final String userId; // Firebase UID of the user this grade belongs to

  Grade({
    this.id,
    required this.subjectName,
    required this.score,
    this.maxScore = 10.0,
    required this.type,
    required this.date,
    this.weight = 1.0,
    this.note,
    this.userId = '',
  });

  /// Điểm quy đổi về hệ 10
  double get scoreOn10 => (score / maxScore) * 10;

  /// Điểm chữ (hệ 4)
  String get letterGrade {
    final s = scoreOn10;
    if (s >= 8.5) return 'A';
    if (s >= 7.0) return 'B';
    if (s >= 5.5) return 'C';
    if (s >= 4.0) return 'D';
    return 'F';
  }

  /// GPA hệ 4
  double get gpa4 {
    final s = scoreOn10;
    if (s >= 8.5) return 4.0;
    if (s >= 8.0) return 3.5;
    if (s >= 7.0) return 3.0;
    if (s >= 6.5) return 2.5;
    if (s >= 5.5) return 2.0;
    if (s >= 5.0) return 1.5;
    if (s >= 4.0) return 1.0;
    return 0.0;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subjectName': subjectName,
      'score': score,
      'maxScore': maxScore,
      'type': type.name,
      'date': date,
      'weight': weight,
      'note': note,
      'userId': userId,
    };
  }

  factory Grade.fromMap(Map<String, dynamic> map) {
    return Grade(
      id: map['id'],
      subjectName: map['subjectName'] ?? '',
      score: (map['score'] ?? 0).toDouble(),
      maxScore: (map['maxScore'] ?? 10).toDouble(),
      type: GradeType.fromString(map['type'] ?? 'assignment'),
      date: map['date'] ?? '',
      weight: (map['weight'] ?? 1.0).toDouble(),
      note: map['note'],
      userId: map['userId'] ?? '',
    );
  }
}

enum GradeType {
  midterm('Giữa kỳ', 0.3),
  final_('Cuối kỳ', 0.5),
  assignment('Bài tập', 0.1),
  quiz('Kiểm tra', 0.1);

  final String displayName;
  final double defaultWeight;
  const GradeType(this.displayName, this.defaultWeight);

  static GradeType fromString(String value) {
    return GradeType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => GradeType.assignment,
    );
  }
}
