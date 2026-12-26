import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../domain/entities/entities.dart';
import '../../core/utils/clock.dart';

class ReminderService {
  final plugin = FlutterLocalNotificationsPlugin();
  bool initialized = false;
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  static const details = NotificationDetails(
    android: AndroidNotificationDetails(
      'idara_appointments',
      'Rendez-vous Idara',
      channelDescription: 'Confirmations et rappels locaux',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );
  Future<void> init() async {
    if (!supported || initialized) return;
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    initialized = true;
  }

  Future<bool> permission() async {
    if (!supported) return false;
    await init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
  }

  int id(Appointment a, int offset) {
    var h = 0;
    for (final c in a.id.codeUnits) {
      h = (h * 31 + c) & 0x1fffffff;
    }
    return h * 3 + offset;
  }

  Future<void> cancel(Appointment a) async {
    if (!supported) return;
    await init();
    for (var i = 0; i < 3; i++) {
      await plugin.cancel(id: id(a, i));
    }
  }

  Future<void> cancelAll() async {
    if (!supported) return;
    await init();
    await plugin.cancelAll();
  }

  Future<void> schedule(
    Appointment a, {
    String title = 'Rendez-vous confirmé',
  }) async {
    if (!supported || demoInstant != null) return;
    await init();
    await cancel(a);
    if (a.status != AppointmentStatus.confirmed) return;
    await plugin.show(
      id: id(a, 0),
      title: title,
      body: '${a.reference} · ${displayDate(a.start)}',
      notificationDetails: details,
    );
    for (final pair in [(24, 1), (1, 2)]) {
      final date = a.start.subtract(Duration(hours: pair.$1));
      if (date.isAfter(nowUtc())) {
        await plugin.zonedSchedule(
          id: id(a, pair.$2),
          title: 'Votre rendez-vous approche',
          body: '${a.reference} · ${displayDate(a.start)}',
          scheduledDate: tz.TZDateTime.from(date, oujda),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }

  Future<void> changed(Appointment a, String title) async {
    if (!supported) return;
    await init();
    await cancel(a);
    await plugin.show(
      id: id(a, 0),
      title: title,
      body: a.reference,
      notificationDetails: details,
    );
  }
}
