import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../localization/egyptian_strings.dart';
import '../models/models.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);

    // Request Android 13+ runtime permission so daily notifications fire even when app is closed
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();
    } catch (_) {}

    _initialized = true;
  }

  static Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// Schedules recurring DAILY local notifications that trigger even when the app is completely closed.
  /// All wording adapts automatically to Male/Female + User preferences.
  static Future<void> rescheduleSmartNotifications({
    required UserProfile profile,
    required bool hasStudiedToday,
    required bool goalAchievedToday,
    required bool hasIncompleteTasks,
  }) async {
    if (!profile.notificationsEnabled) {
      await cancelAll();
      return;
    }
    try {
      await cancelAll();
      final isBoy = profile.isBoy;
      final maxCap = profile.maxDailyNotifications.clamp(1, 5);
      final name = profile.name.isEmpty ? (isBoy ? 'بطل' : 'بطلة') : profile.name;
      int scheduled = 0;

      // 1) Daily Morning Reminder (10:00 AM every day, works even when app is closed)
      if (scheduled < maxCap) {
        await _scheduleDailyTime(
          id: 101,
          hour: 10,
          minute: 0,
          title: 'صباح الفل يا $name ☀️',
          body: EgyptianStrings.notifNotOpened(isBoy),
        );
        scheduled++;
      }

      // 2) Daily Afternoon Check-in (4:00 PM every day)
      if (scheduled < maxCap) {
        await _scheduleDailyTime(
          id: 102,
          hour: 16,
          minute: 0,
          title: 'Yalla Da7 — يلا دح ⚡',
          body: hasIncompleteTasks
              ? EgyptianStrings.notifIncomplete(isBoy)
              : EgyptianStrings.notifOpenedNoStudy(isBoy),
        );
        scheduled++;
      }

      // 3) Daily Evening Streak Protection (9:30 PM every day)
      if (!goalAchievedToday && scheduled < maxCap) {
        await _scheduleDailyTime(
          id: 103,
          hour: 21,
          minute: 30,
          title: 'الـ Streak مستنيك 🔥',
          body: EgyptianStrings.notifStreakRisk(isBoy),
        );
        scheduled++;
      }

      // 4) Optional Comeback Nudge after 3 days of silence
      if (scheduled < maxCap) {
        final threeDays = tz.TZDateTime.now(tz.local).add(const Duration(days: 3));
        await _scheduleOneOff(
          id: 104,
          when: threeDays,
          title: 'وحشتنا يا $name ❤️',
          body: EgyptianStrings.notifAbsent(isBoy),
        );
      }
    } catch (_) {}
  }

  static Future<void> showGoalDoneInstant(bool isBoy) async {
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'yalla_da7_channel',
          'Yalla Da7 Notifications',
          channelDescription: 'إشعارات المذاكرة اليومية من Yalla Da7',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.show(
        201,
        'عاششش 🔥',
        EgyptianStrings.notifGoalDone(isBoy),
        details,
      );
    } catch (_) {}
  }

  static Future<void> _scheduleDailyTime({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var target = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (target.isBefore(now)) {
      target = target.add(const Duration(days: 1));
    }
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'yalla_da7_daily',
        'Yalla Da7 Daily Reminders',
        channelDescription: 'تنبيهات يومية متكررة حتى عند إغلاق التطبيق',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      target,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> _scheduleOneOff({
    required int id,
    required tz.TZDateTime when,
    required String title,
    required String body,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'yalla_da7_comeback',
        'Yalla Da7 Comeback',
        channelDescription: 'تذكير لطيف للرجوع بعد الغياب',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
