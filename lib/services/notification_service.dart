import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// 로컬 알림 (오늘의 추억 / 주간 정리 리마인더)
/// WorkManager를 쓰지 않고 AlarmManager 기반 예약 알림만 사용합니다.
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _dailyId = 1001;
  static const int _weeklyId = 1002;
  static const int _testId = 1003;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'memory_channel',
      '추억 알림',
      channelDescription: '오늘의 추억, 사진 정리 알림',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      color: Color(0xFF7B3FE4),
    ),
  );

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Seoul'));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_heart'),
    );
    await _plugin.initialize(settings);
  }

  /// Android 13+ 알림 권한 요청
  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  static tz.TZDateTime _nextInstance(int hour, int minute, {int? weekday}) {
    final now = tz.TZDateTime.now(tz.local);
    var t = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (weekday != null) {
      while (t.weekday != weekday || !t.isAfter(now)) {
        t = t.add(const Duration(days: 1));
      }
    } else if (!t.isAfter(now)) {
      t = t.add(const Duration(days: 1));
    }
    return t;
  }

  static Future<void> scheduleDailyMemory(int hour, int minute) async {
    await _plugin.cancel(_dailyId);
    await _plugin.zonedSchedule(
      _dailyId,
      '오늘의 추억 💜',
      '몇 년 전 오늘, 어떤 순간이 있었을까요? 추억앨범에서 확인해 보세요.',
      _nextInstance(hour, minute),
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelDailyMemory() => _plugin.cancel(_dailyId);

  /// 매주 일요일 저녁 8시 정리 리마인더
  static Future<void> scheduleWeeklyCleanup() async {
    await _plugin.cancel(_weeklyId);
    await _plugin.zonedSchedule(
      _weeklyId,
      '사진 정리 시간 ✨',
      '이번 주 사진, 5분만 정리해 볼까요? 쓸모없는 사진을 비우고 추억만 남겨요.',
      _nextInstance(20, 0, weekday: DateTime.sunday),
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  static Future<void> cancelWeeklyCleanup() => _plugin.cancel(_weeklyId);

  static Future<void> showTest() => _plugin.show(
        _testId,
        '추억앨범 알림 테스트 💖',
        '알림이 잘 도착했어요!',
        _details,
      );
}
