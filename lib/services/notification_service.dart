import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:flutter/foundation.dart';

/// 로컬 알림.
///
/// 두 종류만 보낸다.
///  1. 접종·검진 기한 알림 (하루 전 09시)
///  2. 기록 리마인더 (매일 21시)
///
/// 추모 모드로 전환하면 [cancelAllForPet] 을 반드시 호출해야 한다.
/// 세상을 떠난 아이에게 접종 알림이 계속 가면 그 보호자는 앱을 지운다.
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  /// 알림 플러그인은 웹과 윈도우를 지원하지 않는다.
  /// 지원하지 않는 곳에서 호출하면 앱이 시작 단계에서 죽으므로
  /// 모든 공개 메서드가 이 값을 먼저 확인한다.
  static bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static const _careChannel = AndroidNotificationDetails(
    'noev_care',
    '케어 일정',
    channelDescription: '접종과 검진 기한을 알려드립니다',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  static const _logChannel = AndroidNotificationDetails(
    'noev_log',
    '기록 리마인더',
    channelDescription: '오늘 기록을 남기도록 알려드립니다',
    importance: Importance.low,
    priority: Priority.low,
  );

  static Future<void> init() async {
    if (!_supported || _ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Seoul'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false, // 권한은 필요한 시점에 따로 요청한다
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
    );
    _ready = true;
  }

  /// 권한 요청. 알림을 실제로 켤 때만 호출한다.
  static Future<bool> requestPermission() async {
    if (!_supported) return false;
    await init();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return true;
  }

  /// 케어 일정 알림. 기한 하루 전 오전 9시에 보낸다.
  static Future<void> scheduleCare({
    required int id,
    required String petName,
    required String taskName,
    required DateTime due,
  }) async {
    if (!_supported) return;
    await init();
    final when = DateTime(due.year, due.month, due.day - 1, 9);
    if (when.isBefore(DateTime.now())) return; // 이미 지난 알림은 걸지 않는다

    await _plugin.zonedSchedule(
      id: id,
      title: '$petName · $taskName',
      body: '내일이 예정일이에요. 병원에 미리 확인해 보세요.',
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: const NotificationDetails(
          android: _careChannel, iOS: DarwinNotificationDetails()),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// 매일 21시 기록 리마인더.
  static Future<void> scheduleDailyLog(String petName) async {
    if (!_supported) return;
    await init();
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, 21);
    if (when.isBefore(now)) when = when.add(const Duration(days: 1));

    await _plugin.zonedSchedule(
      id: _dailyId,
      title: '오늘 $petName은 어땠나요',
      body: '한 줄이면 충분해요. 체중이든 밥이든.',
      scheduledDate: when,
      notificationDetails: const NotificationDetails(
          android: _logChannel, iOS: DarwinNotificationDetails()),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // 매일 반복
    );
  }

  static const _dailyId = 900001;

  static Future<void> cancelDailyLog() async {
    if (!_supported) return;
    await init();
    await _plugin.cancel(id: _dailyId);
  }

  /// 추모 모드 전환 시 호출. 예약된 알림까지 모두 취소한다.
  /// 이 함수가 제대로 동작하는지 반드시 직접 테스트할 것.
  static Future<void> cancelAll() async {
    if (!_supported) return;
    await init();
    await _plugin.cancelAll();
    if (kDebugMode) {
      final pending = await _plugin.pendingNotificationRequests();
      debugPrint('취소 후 남은 예약 알림: ${pending.length} (0이어야 정상)');
    }
  }

  /// 케어 일정이 바뀔 때마다 전체를 다시 건다.
  /// 개별 취소보다 단순하고 누락이 없다.
  static Future<void> resyncCare({
    required String petName,
    required List<({String id, String name, DateTime? due})> tasks,
    required bool enabled,
  }) async {
    if (!_supported) return;
    await init();
    // 케어 알림 구간만 지운다 (1000~8999)
    for (var i = 1000; i < 1000 + 60; i++) {
      await _plugin.cancel(id: i);
    }
    if (!enabled) return;

    var slot = 1000;
    for (final t in tasks) {
      if (t.due == null || slot >= 1060) continue;
      await scheduleCare(
        id: slot++,
        petName: petName,
        taskName: t.name,
        due: t.due!,
      );
    }
  }
}
