import 'package:flutter/material.dart';
import 'dart:convert';

enum SubjectCategory {
  technology('Công nghệ', Colors.blue),
  business('Kinh tế', Colors.green),
  medical('Y khoa', Colors.red),
  arts('Nghệ thuật', Colors.purple),
  science('Khoa học', Colors.orange),
  language('Ngôn ngữ', Colors.teal),
  other('Khác', Colors.grey);

  final String displayName;
  final Color color;

  const SubjectCategory(this.displayName, this.color);

  static SubjectCategory fromString(String value) {
    return SubjectCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SubjectCategory.other,
    );
  }
}

/// Recurrence type for recurring schedules
enum RecurrenceType {
  none('Không lặp'),
  daily('Hàng ngày'),
  weekly('Hàng tuần'),
  monthly('Hàng tháng');

  final String displayName;
  const RecurrenceType(this.displayName);

  static RecurrenceType fromString(String value) {
    return RecurrenceType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RecurrenceType.none,
    );
  }
}

/// Homework/task item inside a schedule
class HomeworkItem {
  final String id;
  final String task;
  final bool isCompleted;

  HomeworkItem({
    required this.id,
    required this.task,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'task': task, 'isCompleted': isCompleted};
  }

  factory HomeworkItem.fromMap(Map<String, dynamic> map) {
    return HomeworkItem(
      id: map['id'] ?? '',
      task: map['task'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  HomeworkItem copyWith({String? id, String? task, bool? isCompleted}) {
    return HomeworkItem(
      id: id ?? this.id,
      task: task ?? this.task,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class Schedule {
  final int? id;
  final String title;
  final String time;
  final String date;
  final String description;
  final SubjectCategory category;

  // Recurring schedule fields
  final RecurrenceType recurrenceType;
  final List<int> recurrenceDays; // 1=Mon, 2=Tue, ..., 7=Sun
  final String? recurrenceEndDate;
  final int? parentId; // Link to parent recurring schedule

  // Notes & Homework
  final String notes;
  final List<HomeworkItem> homework;
  final String? attachmentUrl; // Link to resource/document
  final String userId; // Firebase UID
  final List<String> targetMajors; // Which majors this schedule is visible to

  Schedule({
    this.id,
    required this.title,
    required this.time,
    required this.date,
    required this.description,
    this.category = SubjectCategory.other,
    this.recurrenceType = RecurrenceType.none,
    this.recurrenceDays = const [],
    this.recurrenceEndDate,
    this.parentId,
    this.notes = '',
    this.homework = const [],
    this.attachmentUrl,
    this.userId = '',
    this.targetMajors = const [],
  });

  // Convert Schedule object to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'time': time,
      'date': date,
      'description': description,
      'category': category.name,
      'recurrenceType': recurrenceType.name,
      'recurrenceDays': jsonEncode(recurrenceDays),
      'recurrenceEndDate': recurrenceEndDate,
      'parentId': parentId,
      'notes': notes,
      'homework': jsonEncode(homework.map((h) => h.toMap()).toList()),
      'attachmentUrl': attachmentUrl,
      'userId': userId,
      'targetMajors': targetMajors.join(','),
    };
  }

  // Create Schedule object from Map (from SQLite query)
  factory Schedule.fromMap(Map<String, dynamic> map) {
    List<HomeworkItem> homeworkList = [];
    if (map['homework'] != null && map['homework'].toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(map['homework']) as List;
        homeworkList = decoded
            .map((h) => HomeworkItem.fromMap(h as Map<String, dynamic>))
            .toList();
      } catch (e) {
        homeworkList = [];
      }
    }

    List<int> days = [];
    if (map['recurrenceDays'] != null &&
        map['recurrenceDays'].toString().isNotEmpty) {
      try {
        days = (jsonDecode(map['recurrenceDays']) as List)
            .map((d) => d as int)
            .toList();
      } catch (e) {
        days = [];
      }
    }

    return Schedule(
      id: map['id'],
      title: map['title'],
      time: map['time'],
      date: map['date'],
      description: map['description'],
      category: SubjectCategory.fromString(map['category'] ?? 'other'),
      recurrenceType: RecurrenceType.fromString(
        map['recurrenceType'] ?? 'none',
      ),
      recurrenceDays: days,
      recurrenceEndDate: map['recurrenceEndDate'],
      parentId: map['parentId'],
      notes: map['notes'] ?? '',
      homework: homeworkList,
      attachmentUrl: map['attachmentUrl'],
      userId: map['userId'] ?? '',
      targetMajors: (map['targetMajors'] != null && map['targetMajors'].toString().isNotEmpty)
          ? map['targetMajors'].toString().split(',')
          : [],
    );
  }

  // Create a copy with updated fields
  Schedule copyWith({
    int? id,
    String? title,
    String? time,
    String? date,
    String? description,
    SubjectCategory? category,
    RecurrenceType? recurrenceType,
    List<int>? recurrenceDays,
    String? recurrenceEndDate,
    int? parentId,
    String? notes,
    List<HomeworkItem>? homework,
    String? attachmentUrl,
    String? userId,
    List<String>? targetMajors,
  }) {
    return Schedule(
      id: id ?? this.id,
      title: title ?? this.title,
      time: time ?? this.time,
      date: date ?? this.date,
      description: description ?? this.description,
      category: category ?? this.category,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceDays: recurrenceDays ?? this.recurrenceDays,
      recurrenceEndDate: recurrenceEndDate ?? this.recurrenceEndDate,
      parentId: parentId ?? this.parentId,
      notes: notes ?? this.notes,
      homework: homework ?? this.homework,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      userId: userId ?? this.userId,
      targetMajors: targetMajors ?? this.targetMajors,
    );
  }

  /// Check if this schedule has incomplete homework
  bool get hasIncompleteHomework => homework.any((h) => !h.isCompleted);

  /// Get completed homework count
  int get completedHomeworkCount => homework.where((h) => h.isCompleted).length;

  /// Check if this is a recurring schedule
  bool get isRecurring => recurrenceType != RecurrenceType.none;
}
