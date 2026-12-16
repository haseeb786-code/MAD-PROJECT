import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'store.dart';

class Reminders {
  static final plugin=FlutterLocalNotificationsPlugin();
  static bool ready=false;
  static Future<void> initialize() async {
    tzdata.initializeTimeZones();
    ready=await plugin.initialize(const InitializationSettings(
      android:AndroidInitializationSettings('@mipmap/ic_launcher'))) ?? false;
  }
  static Future<void> cancel(int id) async {
    if(ready) await plugin.cancel(id);
  }
  static Future<bool> schedule(Activity item) async {
    if(!ready || item.id==null) return false;
    final date=DateTime.tryParse('${item.date}T${item.time}:00');
    if(date==null || !date.isAfter(DateTime.now())) return false;
    final android=plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final allowed=await android?.requestNotificationsPermission();
    if(allowed==false) return false;
    await plugin.zonedSchedule(item.id!, 'Care Companion reminder',
      'A planned activity is coming up.', tz.TZDateTime.from(date,tz.UTC),
      const NotificationDetails(android:AndroidNotificationDetails('activities','Activity reminders',
        channelDescription:'Reminders for your planned activities')),
      androidScheduleMode:AndroidScheduleMode.inexactAllowWhileIdle);
    return true;
  }
}
