import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/schedule.dart';
import '../database/db_helper.dart';
import '../utils/web_storage_helper.dart';
import '../utils/auth_service.dart';
import '../utils/role_service.dart';

/// Platform-aware storage adapter
/// Uses SQLite on mobile/desktop and SharedPreferences on web
/// Automatically filters data by current userId (unless admin viewing all)
class StorageAdapter {
  static final StorageAdapter _instance = StorageAdapter._internal();
  factory StorageAdapter() => _instance;
  StorageAdapter._internal();

  final _dbHelper = DatabaseHelper();
  final _auth = AuthService();

  /// Get current user ID for filtering
  String get _currentUserId => _auth.uid;

  /// The userId to filter by — admin can override this to view other users
  String? _selectedUserId;

  /// Set which user's data to view (admin only)
  void setSelectedUser(String? userId) {
    _selectedUserId = userId;
  }

  /// Get the effective userId for queries.
  /// Admin: uses selectedUserId if set, otherwise shows all (null).
  /// User: always filters to own UID.
  String? get _effectiveUserId {
    if (RoleService().isAdmin) {
      return _selectedUserId; // null = show all, or specific user
    }
    return _currentUserId; // regular user sees only own data
  }

  // CREATE - Insert new schedule (auto-attach userId)
  Future<int> insertSchedule(Schedule schedule, {String? forUserId}) async {
    final uid = forUserId ?? _currentUserId;
    final scheduleWithUser = schedule.copyWith(userId: uid);
    if (kIsWeb) {
      await WebStorageHelper.addSchedule(scheduleWithUser);
      return scheduleWithUser.id ?? 0;
    } else {
      return await _dbHelper.insertSchedule(scheduleWithUser);
    }
  }

  // READ - Get schedules (filtered by user + strict major whitelist)
  Future<List<Schedule>> getSchedules({String? userId}) async {
    final uid = userId ?? _effectiveUserId;
    List<Schedule> schedules;

    // For non-admin users, load ALL schedules first so that
    // Admin-created shared schedules are included before major filtering.
    // For admin, respect the userId filter (or show all if null).
    final bool isStudent = !RoleService().isAdmin;
    final String? queryUid = isStudent ? null : uid;

    if (kIsWeb) {
      final all = await WebStorageHelper.loadSchedules();
      if (queryUid != null && queryUid.isNotEmpty) {
        schedules = all.where((s) => s.userId == queryUid).toList();
      } else {
        schedules = all;
      }
    } else {
      schedules = await _dbHelper.getSchedules(userId: queryUid);
    }

    // Apply strict major whitelist for non-admin users
    if (isStudent && _currentUserId.isNotEmpty) {
      // Get student's assigned majors
      List<String> userMajors = [];
      if (kIsWeb) {
        final users = await WebStorageHelper.loadUsers();
        final userMap = users.firstWhere(
          (u) => u['uid'] == _currentUserId,
          orElse: () => <String, dynamic>{},
        );
        final majorStr = userMap['major'] as String? ?? '';
        userMajors = majorStr.isNotEmpty ? majorStr.split(',') : [];
      } else {
        final userMap = await _dbHelper.getUserByUid(_currentUserId);
        final majorStr = userMap?['major'] as String? ?? '';
        userMajors = majorStr.isNotEmpty ? majorStr.split(',') : [];
      }

      // Remove 'Chưa phân loại' from effective majors (it's a placeholder)
      userMajors.removeWhere((m) => m == 'Chưa phân loại' || m.trim().isEmpty);

      if (userMajors.isEmpty) {
        // Student has no assigned major → see nothing
        schedules = [];
      } else {
        // Student has majors → filter
        schedules = schedules.where((s) {
          // Determine effective target majors
          // If schedule has explicit targetMajors, use those
          // Otherwise, auto-map from the schedule's category
          List<String> effectiveTargets = s.targetMajors;
          if (effectiveTargets.isEmpty) {
            final autoMajor = _categoryToMajor(s.category);
            if (autoMajor != null) {
              effectiveTargets = [autoMajor];
            }
          }

          if (effectiveTargets.isEmpty) {
            // 'other' category with no explicit tag → hide
            return false;
          }

          // Check if student's majors overlap with schedule's target majors
          return effectiveTargets.any((m) => userMajors.contains(m));
        }).toList();
      }
    }

    return schedules;
  }

  /// Map SubjectCategory to major name for auto-tagging
  static String? _categoryToMajor(SubjectCategory category) {
    switch (category) {
      case SubjectCategory.technology:
        return 'Công nghệ thông tin';
      case SubjectCategory.business:
        return 'Kinh tế';
      case SubjectCategory.medical:
        return 'Y khoa';
      case SubjectCategory.arts:
        return 'Thiết kế đồ họa';
      case SubjectCategory.language:
        return 'Ngoại ngữ';
      case SubjectCategory.science:
        return 'Điện tử viễn thông';
      case SubjectCategory.other:
        return null; // No auto-mapping
    }
  }

  // READ - Get schedules by category
  Future<List<Schedule>> getSchedulesByCategory(
    SubjectCategory category,
  ) async {
    final allSchedules = await getSchedules();
    return allSchedules.where((s) => s.category == category).toList();
  }

  // UPDATE - Update existing schedule
  Future<int> updateSchedule(Schedule schedule) async {
    if (kIsWeb) {
      await WebStorageHelper.updateSchedule(schedule);
      return 1;
    } else {
      return await _dbHelper.updateSchedule(schedule);
    }
  }

  // DELETE - Delete schedule by ID
  Future<void> deleteSchedule(int id) async {
    if (kIsWeb) {
      await WebStorageHelper.deleteSchedule(id);
    } else {
      await _dbHelper.deleteSchedule(id);
    }
  }

  // DELETE ALL - Clear all schedules
  Future<void> deleteAllSchedules() async {
    if (kIsWeb) {
      await WebStorageHelper.clearAll();
    } else {
      await _dbHelper.deleteAllSchedules();
    }
  }

  // Get statistics by category
  Future<Map<SubjectCategory, int>> getCategoryStatistics() async {
    if (kIsWeb) {
      return await WebStorageHelper.getCategoryStatistics();
    } else {
      return await _dbHelper.getCategoryStatistics(userId: _effectiveUserId);
    }
  }

  // CALENDAR QUERIES - Get schedules by specific date
  Future<List<Schedule>> getSchedulesByDate(DateTime date) async {
    final allSchedules = await getSchedules();
    final dateStr = '${date.day}/${date.month}/${date.year}';
    return allSchedules.where((s) => s.date == dateStr).toList();
  }

  // Get schedules in date range
  Future<List<Schedule>> getSchedulesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final allSchedules = await getSchedules();
    return allSchedules.where((schedule) {
      try {
        final parts = schedule.date.split('/');
        if (parts.length != 3) return false;
        final scheduleDate = DateTime(
          int.parse(parts[2]), // year
          int.parse(parts[1]), // month
          int.parse(parts[0]), // day
        );
        return scheduleDate.isAfter(startDate.subtract(Duration(days: 1))) &&
            scheduleDate.isBefore(endDate.add(Duration(days: 1)));
      } catch (e) {
        return false;
      }
    }).toList();
  }

  // Get all dates that have schedules in a month
  Future<List<DateTime>> getScheduleDatesInMonth(int year, int month) async {
    final allSchedules = await getSchedules();
    final Set<DateTime> dates = {};

    for (var schedule in allSchedules) {
      try {
        final parts = schedule.date.split('/');
        if (parts.length != 3) continue;
        final scheduleDate = DateTime(
          int.parse(parts[2]), // year
          int.parse(parts[1]), // month
          int.parse(parts[0]), // day
        );
        if (scheduleDate.year == year && scheduleDate.month == month) {
          dates.add(DateTime(year, month, scheduleDate.day));
        }
      } catch (e) {
        continue;
      }
    }

    return dates.toList();
  }

  // ==================== USER MANAGEMENT ====================

  /// Get all users (Admin only capability naturally, but accessible here)
  Future<List<Map<String, dynamic>>> getUsers() async {
    if (kIsWeb) {
      return await WebStorageHelper.loadUsers();
    } else {
      return await _dbHelper.getUsers();
    }
  }

  /// Insert or update user details
  Future<void> insertUser(Map<String, dynamic> userMap) async {
    if (kIsWeb) {
      await WebStorageHelper.insertUser(userMap);
    } else {
      await _dbHelper.insertUser(userMap);
    }
  }

  /// Update a specific user's major
  Future<void> updateUserMajor(String uid, String major) async {
    if (kIsWeb) {
      await WebStorageHelper.updateUserMajor(uid, major);
    } else {
      await _dbHelper.updateUserMajor(uid, major);
    }
  }
}
