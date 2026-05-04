import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const _channel = AndroidNotificationChannel(
    'study_abroad_alerts',
    'Study Abroad Alerts',
    description: 'Scholarship deadlines, learning reminders, and app updates.',
    importance: Importance.high,
  );

  Future<void> init() async {
    if (_initialized) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);

    await _plugin.initialize(settings: settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
    await requestPermission();

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final androidGranted =
        await android?.requestNotificationsPermission() ?? true;

    final ios = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    return androidGranted && (ios ?? true);
  }

  Future<void> showScholarshipDeadline() async {
    await init();
    await _show(
      id: 1001,
      title: 'Scholarship deadline reminder',
      body:
          'Review your shortlisted scholarships and prepare essays, transcripts, and English test documents.',
      payload: 'scholarship_deadline',
    );
  }

  Future<void> showStudyReminder() async {
    await init();
    await _show(
      id: 1002,
      title: 'Time for English practice',
      body:
          'Complete one vocab hunt or grammar quiz today to keep your XP growing.',
      payload: 'study_reminder',
    );
  }

  Future<void> showFeatureUpdate() async {
    await init();
    await _show(
      id: 1003,
      title: 'New abroad tools are ready',
      body:
          'Scholarship filters, article guides, LBS map, and sensor refresh are now available.',
      payload: 'feature_update',
    );
  }

  Future<void> scheduleDailyStudyReminder() async {
    await init();
    await _plugin.periodicallyShow(
      id: 2001,
      title: 'Daily study abroad practice',
      body: 'Spend 10 minutes on vocabulary or scholarship planning today.',
      repeatInterval: RepeatInterval.daily,
      notificationDetails: _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'daily_study_reminder',
    );
  }

  Future<void> cancelScheduledReminders() async {
    await init();
    await _plugin.cancel(id: 2001);
  }

  Future<void> _show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details(),
      payload: payload,
    );
  }

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'study_abroad_alerts',
        'Study Abroad Alerts',
        channelDescription:
            'Scholarship deadlines, learning reminders, and app updates.',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }
}
