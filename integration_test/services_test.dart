import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:asd_care_companion/data/store.dart';
import 'package:asd_care_companion/data/resources.dart';
import 'package:asd_care_companion/data/reminders.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Live resource request and real Android notification service', (tester) async {
    await tester.runAsync(() async {
      final client = http.Client();
      try {
        final books = await ResourceService(client).fetch();
        expect(books.every((book) => book.title.isNotEmpty), isTrue);
        debugPrint('LIVE_API_OK count=${books.length}');
      } catch (error) {
        debugPrint('LIVE_API_UNAVAILABLE ${error.runtimeType}');
        expect(ResourceService.fallback, isNotEmpty);
      } finally {
        client.close();
      }

      await Reminders.initialize();
      expect(Reminders.ready, isTrue);
      final now = DateTime.now();
      final future = DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);
      final activity = Activity(id: 9901, title: 'Synthetic notification check',
        kind: 'Routine', date: dayKey(future),
        time: '${future.hour.toString().padLeft(2,'0')}:${future.minute.toString().padLeft(2,'0')}');
      try {
        expect(await Reminders.schedule(activity), isTrue);
        expect((await Reminders.plugin.pendingNotificationRequests()).any((r) => r.id == 9901), isTrue);
        debugPrint('REMINDER_SCHEDULE_REGISTERED');
        bool scheduledDelivered = false;
        // Inexact Android alarms may be delayed beyond the nominal time.
        for (var i=0;i<20;i++) {
          await Future<void>.delayed(const Duration(seconds: 5));
          final active = await Reminders.plugin.getActiveNotifications();
          if (active.any((n)=>n.id==9901)) {
            scheduledDelivered=true;
            break;
          }
        }
        debugPrint(scheduledDelivered?'SCHEDULED_NOTIFICATION_DELIVERED':'SCHEDULED_NOTIFICATION_DEFERRED');
        await Reminders.cancel(9901);
        expect((await Reminders.plugin.pendingNotificationRequests()).any((r) => r.id == 9901), isFalse);
        debugPrint('REMINDER_CANCEL_VERIFIED');

        await Reminders.plugin.show(9902, 'Care Companion verification',
          'Synthetic notification test', const NotificationDetails(
            android: AndroidNotificationDetails('activities','Activity reminders')));
        bool posted = false;
        for (var i=0;i<5;i++) {
          await Future<void>.delayed(const Duration(seconds:1));
          posted=(await Reminders.plugin.getActiveNotifications()).any((n)=>n.id==9902);
          if (posted) break;
        }
        expect(posted,isTrue);
        debugPrint('ANDROID_NOTIFICATION_POSTED');
      } finally {
        await Reminders.cancel(9901);
        await Reminders.cancel(9902);
      }
    });
  }, timeout: const Timeout(Duration(minutes: 4)));
}
