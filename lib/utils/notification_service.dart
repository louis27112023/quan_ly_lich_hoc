import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import '../models/schedule.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    // Web không hỗ trợ flutter_local_notifications
    if (kIsWeb) {
      _isInitialized = true;
      return;
    }

    if (_isInitialized) return;

    // Khởi tạo timezone
    tzdata.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iOSSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iOSSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
      },
    );

    _isInitialized = true;
  }

  // Lên lịch thông báo cho một schedule
  Future<void> scheduleNotification({
    required Schedule schedule,
    required int minutesBefore,
  }) async {
    if (kIsWeb) return; // Web không hỗ trợ notifications

    try {
      // Parse date và time
      final dateParts = schedule.date.split('/');
      final timeParts = schedule.time.split(':');

      final scheduleDateTime = DateTime(
        int.parse(dateParts[2]), // year
        int.parse(dateParts[1]), // month
        int.parse(dateParts[0]), // day
        int.parse(timeParts[0]), // hour
        int.parse(timeParts[1]), // minute
      );

      // Tính thời gian thông báo
      final notificationTime = scheduleDateTime.subtract(
        Duration(minutes: minutesBefore),
      );

      // Nếu thời gian đã qua, không lên lịch
      if (notificationTime.isBefore(DateTime.now())) {
        return;
      }

      final tzScheduleTime = tz.TZDateTime.from(notificationTime, tz.local);

      await _notificationsPlugin.zonedSchedule(
        schedule.id ?? 0,
        'Nhắc nhở lịch học',
        '${schedule.title} - ${schedule.time}',
        tzScheduleTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'schedule_channel',
            'Nhắc nhở lịch học',
            channelDescription: 'Thông báo nhắc nhở lịch học sắp tới',
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            sound: 'default',
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      print('Error scheduling notification: $e');
    }
  }

  // Hủy thông báo
  Future<void> cancelNotification(int id) async {
    if (kIsWeb) return;
    await _notificationsPlugin.cancel(id);
  }

  // Hủy tất cả thông báo
  Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;
    await _notificationsPlugin.cancelAll();
  }

  // Hiển thị thông báo ngay lập tức (test)
  Future<void> showTestNotification(String title, String body) async {
    if (kIsWeb) return;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'test_channel',
          'Test Notifications',
          channelDescription: 'Test notification channel',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notificationsPlugin.show(0, title, body, notificationDetails);
  }
}
