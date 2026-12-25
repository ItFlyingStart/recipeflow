import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Timers that ring while the app is closed. Replaced by a fake in tests.
abstract interface class TimerNotifications {
  /// Whether the user allows notifications; asks when that is still possible.
  Future<bool> requestPermission();

  /// Whether Android will ring on time and not some minutes later.
  Future<bool> isExact();

  /// Opens the Android settings for exact alarms.
  Future<void> requestExact();

  Future<void> schedule(
    int id,
    DateTime at, {
    required String title,
    required String body,
    required String channel,
    required String channelInfo,
  });

  Future<void> cancel(int id);

  /// Calls [onOpen] whenever the user taps a notification, also when that
  /// started the app.
  Future<void> listen(void Function() onOpen);
}

class AndroidTimerNotifications implements TimerNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  void Function()? _onOpen;
  late final Future<void> _ready = _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
    onDidReceiveNotificationResponse: (_) => _onOpen?.call(),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();

  @override
  Future<bool> requestPermission() async {
    await _ready;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> isExact() async {
    await _ready;
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<void> requestExact() async {
    await _ready;
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> schedule(
    int id,
    DateTime at, {
    required String title,
    required String body,
    required String channel,
    required String channelInfo,
  }) async {
    final exact = await isExact();
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      // A moment in time, so the time zone does not matter.
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'timers',
          channel,
          channelDescription: channelInfo,
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
          sound: const RawResourceAndroidNotificationSound('timer_bell'),
          audioAttributesUsage: AudioAttributesUsage.alarm,
        ),
      ),
      androidScheduleMode: exact
          ? AndroidScheduleMode.alarmClock
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _ready;
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> listen(void Function() onOpen) async {
    _onOpen = onOpen;
    await _ready;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) onOpen();
  }
}
