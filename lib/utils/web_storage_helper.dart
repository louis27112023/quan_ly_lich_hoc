import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/schedule.dart';

/// Web-compatible storage using SharedPreferences
/// This is a fallback for web platform where SQLite doesn't work well
class WebStorageHelper {
  static const String _scheduleKey = 'schedules_data';
  static const String _userKey = 'users_data';

  // Save all users
  static Future<void> saveUsers(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(users);
    await prefs.setString(_userKey, jsonString);
  }

  // Load all users
  static Future<List<Map<String, dynamic>>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_userKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => Map<String, dynamic>.from(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Add user
  static Future<void> insertUser(Map<String, dynamic> userMap) async {
    final users = await loadUsers();
    
    // Check if user exists
    final index = users.indexWhere((u) => u['uid'] == userMap['uid']);
    if (index != -1) {
      // Update existing
      final merged = Map<String, dynamic>.from(users[index])..addAll(userMap);
      users[index] = merged;
    } else {
      // Create new
      if (!userMap.containsKey('major')) userMap['major'] = '';
      users.add(userMap);
    }
    
    await saveUsers(users);
  }

  // Update user major
  static Future<void> updateUserMajor(String uid, String major) async {
    final users = await loadUsers();
    final index = users.indexWhere((u) => u['uid'] == uid);
    if (index != -1) {
      users[index]['major'] = major;
      await saveUsers(users);
    }
  }

  // Save all schedules
  static Future<void> saveSchedules(List<Schedule> schedules) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = schedules.map((s) => s.toMap()).toList();
    final jsonString = jsonEncode(jsonList);
    await prefs.setString(_scheduleKey, jsonString);
  }

  // Load all schedules
  static Future<List<Schedule>> loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_scheduleKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((json) => Schedule.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Add schedule
  static Future<void> addSchedule(Schedule schedule) async {
    final schedules = await loadSchedules();

    // Generate new ID
    int newId = 1;
    if (schedules.isNotEmpty) {
      newId =
          schedules.map((s) => s.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    }

    final newSchedule = schedule.copyWith(id: newId);
    schedules.add(newSchedule);
    await saveSchedules(schedules);
  }

  // Update schedule
  static Future<void> updateSchedule(Schedule schedule) async {
    final schedules = await loadSchedules();
    final index = schedules.indexWhere((s) => s.id == schedule.id);

    if (index != -1) {
      schedules[index] = schedule;
      await saveSchedules(schedules);
    }
  }

  // Delete schedule
  static Future<void> deleteSchedule(int id) async {
    final schedules = await loadSchedules();
    schedules.removeWhere((s) => s.id == id);
    await saveSchedules(schedules);
  }

  // Clear all schedules
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_scheduleKey);
  }

  // Get statistics
  static Future<Map<SubjectCategory, int>> getCategoryStatistics() async {
    final schedules = await loadSchedules();
    Map<SubjectCategory, int> stats = {};

    for (var schedule in schedules) {
      stats[schedule.category] = (stats[schedule.category] ?? 0) + 1;
    }

    return stats;
  }
}
