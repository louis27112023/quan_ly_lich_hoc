import 'package:shared_preferences/shared_preferences.dart';

class NotificationPreferencesHelper {
  static const String _notificationEnabledKey = 'notifications_enabled';
  static const String _minutesBeforeKey = 'notification_minutes_before';

  // Lấy trạng thái bật/tắt notification
  static Future<bool> isNotificationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationEnabledKey) ?? true; // Mặc định bật
  }

  // Bật/tắt notification
  static Future<void> setNotificationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationEnabledKey, enabled);
    print('DEBUG: setNotificationEnabled($enabled) saved, current value: ${prefs.getBool(_notificationEnabledKey)}');
  }

  // Lấy thời gian nhắc nhở (phút trước giờ học)
  static Future<int> getMinutesBefore() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(_minutesBeforeKey) ?? 15; // Mặc định 15 phút
    print('DEBUG: getMinutesBefore() = $value');
    return value;
  }

  // Cài đặt thời gian nhắc nhở
  static Future<void> setMinutesBefore(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_minutesBeforeKey, minutes);
    print('DEBUG: setMinutesBefore($minutes) saved, current value: ${prefs.getInt(_minutesBeforeKey)}');
  }
}
