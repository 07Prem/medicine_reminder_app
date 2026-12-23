import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_reminder_app/models/medicine.dart';
import 'package:medicine_reminder_app/services/notification_service.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const device = MethodChannel('medicine_reminder/device');
  const notifications = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(device, null);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      notifications,
      null,
    );
  });

  test(
    'Android schedules in the device zone and falls back without exact access',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final messenger = binding.defaultBinaryMessenger;
      final cancelled = <int>[];
      final schedules = <Map<dynamic, dynamic>>[];
      var cleared = false;
      var pending = <Map<String, Object?>>[
        {'id': 7},
      ];
      messenger.setMockMethodCallHandler(
        device,
        (call) async => 'Asia/Kolkata',
      );
      messenger.setMockMethodCallHandler(notifications, (call) async {
        switch (call.method) {
          case 'initialize':
            return true;
          case 'pendingNotificationRequests':
            return pending;
          case 'cancel':
            cancelled.add(call.arguments['id'] as int);
          case 'cancelAll':
            cleared = true;
          case 'zonedSchedule':
            final arguments = call.arguments as Map<dynamic, dynamic>;
            schedules.add(arguments);
            if (arguments['platformSpecifics']['scheduleMode'] ==
                'exactAllowWhileIdle') {
              throw PlatformException(code: 'exact_alarms_not_permitted');
            }
          default:
            fail('Unexpected notification call ${call.method}');
        }
        return null;
      });

      final now = DateTime.now();
      final service = NotificationService();
      final medicines = [
        Medicine(
          id: 'medicine-1',
          name: 'Test medicine',
          dosage: '1 tablet',
          type: 'Tablet',
          frequency: 'Once a day',
          reminderTimes: ['08:15'],
          startDate: now,
          endDate: now.add(const Duration(days: 5)),
          createdAt: now,
        ),
      ];
      await service.syncReminders(medicines);

      expect(cancelled, [7]);
      expect(schedules, hasLength(2));
      final reminder = schedules.last;
      expect(reminder['id'], schedules.first['id']);
      expect(reminder['timeZoneName'], 'Asia/Kolkata');
      expect(reminder['scheduledDateTime'], contains('T08:15:00'));
      expect(
        reminder['platformSpecifics']['scheduleMode'],
        'inexactAllowWhileIdle',
      );

      pending = [
        {'id': reminder['id'], 'payload': reminder['payload']},
      ];
      await service.syncReminders(medicines);
      expect(schedules, hasLength(2));

      await service.syncReminders(medicines, restore: true);
      expect(schedules, hasLength(4));

      await service.syncReminders([]);
      expect(cleared, isTrue);
    },
  );

  test(
    'Normalizes legacy Asia/Calcutta timezone, skips expired medicines, and uses Silent channel',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final messenger = binding.defaultBinaryMessenger;
      final schedules = <Map<dynamic, dynamic>>[];
      messenger.setMockMethodCallHandler(
        device,
        (call) async => 'Asia/Calcutta',
      );
      messenger.setMockMethodCallHandler(notifications, (call) async {
        switch (call.method) {
          case 'initialize':
            return true;
          case 'pendingNotificationRequests':
            return <Map<String, Object?>>[];
          case 'cancel':
          case 'cancelAll':
            return null;
          case 'zonedSchedule':
            schedules.add(call.arguments as Map<dynamic, dynamic>);
            return null;
          default:
            fail('Unexpected notification call ${call.method}');
        }
      });

      final now = DateTime.now();
      final service = NotificationService();
      final medicines = [
        Medicine(
          id: 'expired-med',
          name: 'Old medicine',
          dosage: '1 pill',
          type: 'Tablet',
          frequency: 'Once a day',
          reminderTimes: ['07:00'],
          startDate: now.subtract(const Duration(days: 10)),
          endDate: now.subtract(const Duration(days: 1)),
          createdAt: now,
        ),
        Medicine(
          id: 'active-med',
          name: 'Active medicine',
          dosage: '2 pills',
          type: 'Tablet',
          frequency: 'Once a day',
          reminderTimes: ['09:30'],
          startDate: now,
          endDate: now.add(const Duration(days: 5)),
          createdAt: now,
        ),
      ];

      await service.syncReminders(medicines, reminderSound: 'Silent');
      expect(schedules, hasLength(1));
      expect(schedules.single['timeZoneName'], 'Asia/Kolkata');
      expect(
        schedules.single['platformSpecifics']['channelId'],
        'medicine_alarm_v2_silent',
      );
      expect(schedules.single['platformSpecifics']['playSound'], isFalse);

      schedules.clear();
      await service.syncReminders(medicines, reminderSound: 'Default');
      expect(schedules, hasLength(1));
      final alarmSpec = schedules.single['platformSpecifics'];
      expect(alarmSpec['channelId'], 'medicine_alarm_v2_default');
      expect(alarmSpec['fullScreenIntent'], isTrue);
      expect(alarmSpec['ongoing'], isTrue);
      expect(alarmSpec['additionalFlags'], [4]); // FLAG_INSISTENT looping alarm
    },
  );
}
