import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import '../models/reminder.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static const AndroidNotificationDetails _androidDetails = AndroidNotificationDetails(
    'recorder_reminders',
    '录音提醒',
    channelDescription: '录音关联的提醒通知',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
    const android = AndroidInitializationSettings('@drawable/ic_launcher');
    const initSettings = InitializationSettings(android: android);
    await _plugin.initialize(initSettings, onDidReceiveNotificationResponse: _onSelect);
    await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    _initialized = true;
  }

  static void _onSelect(NotificationResponse? response) {
    if (response?.payload != null && response!.payload!.isNotEmpty) {
      // Payload 可存 recordingId，用于 deep link
    }
  }

  static Future<void> scheduleReminder(Reminder reminder) async {
    await init();
    final id = reminder.id.hashCode.abs() % 2147483647;
    final scheduled = tz.TZDateTime.from(reminder.dueAt, tz.local);
    await _plugin.zonedSchedule(
      id,
      '录音提醒',
      reminder.title,
      scheduled,
      const NotificationDetails(android: _androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: reminder.recordingId,
    );
  }

  static Future<void> cancelReminder(String reminderId) async {
    await _plugin.cancel(reminderId.hashCode.abs() % 2147483647);
  }
}
