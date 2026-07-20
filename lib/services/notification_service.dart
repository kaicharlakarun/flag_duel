import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  static const int _dailyChallengeId = 1001;
  static const int _streakSaverId = 1002;
  static const int _duelTauntTuesdayId = 1003;
  static const int _duelTauntFridayId = 1004;
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _notificationsPermissionAskedKey = 'notifications_permission_asked';

  Future<void> initialize() async {
    if (_isInitialized) return;
    tz.initializeTimeZones();
    final String timeZoneName = await _getLocalTimeZone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationTapped,
    );
    _isInitialized = true;
    if (kDebugMode) debugPrint('NotificationService: Initialized with timezone $timeZoneName');
  }

  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsPermissionAskedKey, true);
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return false;
    final granted = await androidPlugin.requestNotificationsPermission();
    return granted ?? false;
  }

  Future<bool> wasPermissionAsked() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsPermissionAskedKey) ?? false;
  }

  Future<bool> areNotificationsEnabled() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return false;
    return await androidPlugin.areNotificationsEnabled() ?? false;
  }

  Future<void> scheduleAllNotifications({
    required bool dailyChallengeCompletedToday,
    required int currentStreak,
  }) async {
    if (!_isInitialized) await initialize();
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_notificationsEnabledKey) ?? true;
    if (!enabled) return;
    await cancelAllNotifications();
    await _scheduleDailyChallenge();
    await _scheduleStreakSaver(
      completedToday: dailyChallengeCompletedToday,
      streak: currentStreak,
    );
    await _scheduleDuelTaunts();
    if (kDebugMode) debugPrint('NotificationService: All notifications scheduled');
  }

  Future<void> _scheduleDailyChallenge() async {
    await _plugin.zonedSchedule(
      _dailyChallengeId,
      '🏳️ Daily Challenge is Ready!',
      'A fresh set of flags awaits. Can you get 10/10 today?',
      _nextInstanceOfTime(hour: 9, minute: 0),
      _buildNotificationDetails(
        channelId: 'daily_challenge',
        channelName: 'Daily Challenge',
        channelDescription: 'Daily flag challenge reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleStreakSaver({
    required bool completedToday,
    required int streak,
  }) async {
    if (completedToday) return;
    final title = streak > 0
        ? '🔥 Don\'t break your $streak day streak!'
        : '⚡ Your daily challenge is waiting!';
    final body = streak > 0
        ? 'You\'ve been on a roll! Play today\'s challenge before midnight.'
        : 'Test your flag knowledge — a new challenge is ready!';
    await _plugin.zonedSchedule(
      _streakSaverId,
      title,
      body,
      _nextInstanceOfTime(hour: 20, minute: 0),
      _buildNotificationDetails(
        channelId: 'streak_saver',
        channelName: 'Streak Saver',
        channelDescription: 'Streak protection reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleDuelTaunts() async {
    const taunts = [
      ('🤖 The AI wants a rematch!', 'It thinks you got lucky last time. Prove it wrong in a duel.'),
      ('⚔️ AI Challenge Incoming!', 'Can you beat the AI\'s flag knowledge? A 60-second duel awaits.'),
      ('🏳️ The AI is ready to duel!', 'Think you know more flags than our AI? Prove it now!'),
      ('🌍 New Duel Available!', 'The AI has been studying flags all week. Can you still beat it?'),
    ];
    final week = DateTime.now().weekOfYear;
    final t1 = taunts[week % taunts.length];
    final t2 = taunts[(week + 1) % taunts.length];
    final details = _buildNotificationDetails(
      channelId: 'duel_taunt',
      channelName: 'AI Duel Challenges',
      channelDescription: 'AI duel challenge notifications',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    await _plugin.zonedSchedule(
      _duelTauntTuesdayId,
      t1.$1,
      t1.$2,
      _nextInstanceOfWeekdayTime(weekday: DateTime.tuesday, hour: 15, minute: 0),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
    await _plugin.zonedSchedule(
      _duelTauntFridayId,
      t2.$1,
      t2.$2,
      _nextInstanceOfWeekdayTime(weekday: DateTime.friday, hour: 15, minute: 0),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> cancelAllNotifications() async => await _plugin.cancelAll();
  Future<void> cancelStreakSaver() async => await _plugin.cancel(_streakSaverId);

  Future<void> onDailyChallengeCompleted(int newStreak) async {
    await cancelStreakSaver();
    await _plugin.zonedSchedule(
      _streakSaverId,
      '🔥 Don\'t break your $newStreak day streak!',
      'You\'ve been on a roll! Play today\'s challenge before midnight.',
      _nextInstanceOfTime(hour: 20, minute: 0, forceNextDay: true),
      _buildNotificationDetails(
        channelId: 'streak_saver',
        channelName: 'Streak Saver',
        channelDescription: 'Streak protection reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
    if (kDebugMode) debugPrint('NotificationService: Streak saver updated — streak: $newStreak');
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);
    if (!enabled) await cancelAllNotifications();
  }

  Future<bool> areNotificationsSettingEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  NotificationDetails _buildNotificationDetails({
    required String channelId,
    required String channelName,
    required String channelDescription,
    required Importance importance,
    required Priority priority,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: importance,
        priority: priority,
        icon: '@mipmap/ic_launcher',
        color: const Color(0xFFF5A623),
        enableLights: true,
        ledColor: const Color(0xFFF5A623),
        ledOnMs: 1000,
        ledOffMs: 500,
        playSound: true,
        enableVibration: true,
        styleInformation: const BigTextStyleInformation(''),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  tz.TZDateTime _nextInstanceOfTime({
    required int hour,
    required int minute,
    bool forceNextDay = false,
  }) {
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, hour, minute,
    );
    if (scheduled.isBefore(now) || forceNextDay) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  tz.TZDateTime _nextInstanceOfWeekdayTime({
    required int weekday,
    required int hour,
    required int minute,
  }) {
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, hour, minute,
    );
    while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<String> _getLocalTimeZone() async {
    try {
      final String timeZone = DateTime.now().timeZoneName;
      try {
        tz.getLocation(timeZone);
        return timeZone;
      } catch (_) {
        return _offsetToTimezone(DateTime.now().timeZoneOffset);
      }
    } catch (_) {
      return 'UTC';
    }
  }

  String _offsetToTimezone(Duration offset) {
    switch (offset.inHours) {
      case -12: return 'Etc/GMT+12';
      case -11: return 'Pacific/Pago_Pago';
      case -10: return 'Pacific/Honolulu';
      case -9:  return 'America/Anchorage';
      case -8:  return 'America/Los_Angeles';
      case -7:  return 'America/Denver';
      case -6:  return 'America/Chicago';
      case -5:  return 'America/New_York';
      case -4:  return 'America/Halifax';
      case -3:  return 'America/Sao_Paulo';
      case -2:  return 'Atlantic/South_Georgia';
      case -1:  return 'Atlantic/Azores';
      case 0:   return 'Europe/London';
      case 1:   return 'Europe/Paris';
      case 2:   return 'Europe/Helsinki';
      case 3:   return 'Asia/Riyadh';
      case 4:   return 'Asia/Dubai';
      case 5:   return 'Asia/Karachi';
      case 6:   return 'Asia/Dhaka';
      case 7:   return 'Asia/Bangkok';
      case 8:   return 'Asia/Shanghai';
      case 9:   return 'Asia/Tokyo';
      case 10:  return 'Australia/Sydney';
      case 11:  return 'Pacific/Noumea';
      case 12:  return 'Pacific/Auckland';
      default:  return 'UTC';
    }
  }

  static void _onNotificationTapped(NotificationResponse response) {
    if (kDebugMode) debugPrint('NotificationService: Tapped — id: ${response.id}');
  }

  @pragma('vm:entry-point')
  static void _onBackgroundNotificationTapped(NotificationResponse response) {
    if (kDebugMode) debugPrint('NotificationService: Background tapped — id: ${response.id}');
  }
}

extension DateTimeWeek on DateTime {
  int get weekOfYear {
    final startOfYear = DateTime(year, 1, 1);
    final diff = difference(startOfYear).inDays;
    return (diff / 7).floor() + 1;
  }
}