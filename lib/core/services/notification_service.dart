import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants/app_strings.dart';

class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings: settings);
  }

  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return true;
  }

  Future<void> showCheckIn(String habitTitle) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'habit_checkins',
        AppStrings.notificationChannelName,
        channelDescription: AppStrings.notificationChannelDescription,
        importance: Importance.low,
        priority: Priority.low,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(
      id: habitTitle.hashCode,
      title: AppStrings.notificationTitle,
      body: AppStrings.notificationBody(habitTitle),
      notificationDetails: details,
    );
  }
}
