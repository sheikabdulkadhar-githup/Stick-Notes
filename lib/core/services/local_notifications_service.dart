import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';

class LocalNotificationsService {
  static final LocalNotificationsService _instance =
      LocalNotificationsService._internal();

  factory LocalNotificationsService() => _instance;

  LocalNotificationsService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();

      try {
        tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
      } catch (e) {
        debugPrint('Could not set timezone, using UTC: $e');
        tz.setLocalLocation(tz.UTC);
      }

      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );

      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(
        settings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notification tapped: ${response.payload}');
        },
      );

      await _requestPermissions();

      _isInitialized = true;
      debugPrint('✅ Local notifications initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing notifications: $e');
    }
  }

  Future<bool> _requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      if (androidImplementation != null) {
        final bool? notificationGranted = await androidImplementation
            .requestNotificationsPermission();
        debugPrint('Notification permission: $notificationGranted');

        final bool? exactAlarmGranted = await androidImplementation
            .requestExactAlarmsPermission();
        debugPrint('Exact alarm permission: $exactAlarmGranted');

        return notificationGranted == true && exactAlarmGranted == true;
      }
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final bool? result = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return result ?? false;
    }
    return false;
  }

  Future<int> scheduleNotification({
    required String title,
    required String body,
    required DateTime scheduledTime,
    int? id,
    String? payload,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    final notificationId = id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;

    if (scheduledTime.isBefore(DateTime.now())) {
      debugPrint('❌ Cannot schedule notification in the past');
      return notificationId;
    }

    try {
      final tz.TZDateTime scheduledDate = tz.TZDateTime.from(
        scheduledTime,
        tz.local,
      );

      final now = tz.TZDateTime.now(tz.local);
      final difference = scheduledDate.difference(now);

      debugPrint('📅 Scheduling notification:');
      debugPrint('   ID: $notificationId');
      debugPrint('   Title: $title');
      debugPrint('   Scheduled for: $scheduledDate');
      debugPrint('   Current time: $now');
      debugPrint('   Time until notification: ${difference.inMinutes} minutes');

      await _notificationsPlugin.zonedSchedule(
        notificationId,
        title,
        body,
        scheduledDate,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'note_reminder_channel',
            'Note Reminders',
            channelDescription: 'Notifications for note reminders',
            importance: Importance.max,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.public,
            autoCancel: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );

      debugPrint(
        '✅ Notification scheduled successfully with ID: $notificationId',
      );

      final pending = await getPendingNotifications();
      debugPrint('📋 Total pending notifications: ${pending.length}');
      for (var p in pending) {
        debugPrint('   - ID: ${p.id}, Title: ${p.title}');
      }

      return notificationId;
    } catch (e) {
      debugPrint('❌ Error scheduling notification: $e');
      debugPrint('Stack trace: ${StackTrace.current}');

      try {
        final tz.TZDateTime scheduledDate = tz.TZDateTime.from(
          scheduledTime,
          tz.local,
        );

        await _notificationsPlugin.zonedSchedule(
          notificationId,
          title,
          body,
          scheduledDate,
          NotificationDetails(
            android: AndroidNotificationDetails(
              'note_reminder_channel',
              'Note Reminders',
              channelDescription: 'Notifications for note reminders',
              importance: Importance.max,
              priority: Priority.high,
              enableVibration: true,
              playSound: true,
              fullScreenIntent: true,
              category: AndroidNotificationCategory.reminder,
              visibility: NotificationVisibility.public,
              autoCancel: true,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: payload,
        );

        debugPrint(
          '⚠️ Notification scheduled with inexact mode, ID: $notificationId',
        );
        return notificationId;
      } catch (e) {
        debugPrint(
          '❌ Failed to schedule notification even with inexact mode: $e',
        );
        return notificationId;
      }
    }
  }

  Future<void> showImmediateNotification({
    required String title,
    required String body,
    int? id,
    String? payload,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    final notificationId = id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;

    try {
      await _notificationsPlugin.show(
        notificationId,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'note_reminder_channel',
            'Note Reminders',
            channelDescription: 'Notifications for note reminders',
            importance: Importance.max,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
      );
      debugPrint('✅ Immediate notification shown with ID: $notificationId');
    } catch (e) {
      debugPrint('❌ Error showing immediate notification: $e');
    }
  }

  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
    debugPrint('🗑️ Cancelled notification with ID: $id');
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
    debugPrint('🗑️ Cancelled all notifications');
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notificationsPlugin.pendingNotificationRequests();
  }

  Future<void> checkPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      if (androidImplementation != null) {
        final bool? areNotificationsEnabled = await androidImplementation
            .areNotificationsEnabled();
        debugPrint('Notifications enabled: $areNotificationsEnabled');
      }
    }
  }
}
