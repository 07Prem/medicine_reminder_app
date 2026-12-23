import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/medicine.dart';

typedef NotificationActionCallback = Future<void> Function({
  required String actionId,
  required String medicineId,
  required String medicineName,
  required String dosage,
  required String scheduledTime,
});

const String kActionMarkTaken = 'mark_taken';
const String kActionSnooze = 'snooze_10';

@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  debugPrint('Background notification action: ${response.actionId}');
  if (response.actionId == kActionSnooze &&
      response.payload != null &&
      response.payload!.isNotEmpty) {
    try {
      final decoded = jsonDecode(response.payload!);
      if (decoded is List && decoded.length >= 4) {
        final service = NotificationService();
        await service.init();
        final medicineId = decoded[0].toString();
        final soundIndex = medicineId == 'test' ? 4 : 5;
        final reminderSound = decoded.length > soundIndex
            ? decoded[soundIndex].toString()
            : 'Default';
        await service.scheduleSnoozeNotification(
          medicineId: medicineId,
          medicineName: decoded[1].toString(),
          dosage: decoded[2].toString(),
          scheduledTime: decoded[3].toString(),
          reminderSound: reminderSound,
        );
      }
    } catch (error) {
      debugPrint('Error snoozing notification in background: $error');
    }
  }
}

class NotificationService {
  static const _device = MethodChannel('medicine_reminder/device');
  static const _legacyTimeZoneAliases = <String, String>{
    'Asia/Calcutta': 'Asia/Kolkata',
    'Asia/Saigon': 'Asia/Ho_Chi_Minh',
    'Asia/Katmandu': 'Asia/Kathmandu',
    'Asia/Rangoon': 'Asia/Yangon',
    'Asia/Dacca': 'Asia/Dhaka',
    'Asia/Thimbu': 'Asia/Thimphu',
    'Asia/Ujung_Pandang': 'Asia/Makassar',
    'Asia/Chungking': 'Asia/Shanghai',
    'US/Eastern': 'America/New_York',
    'US/Central': 'America/Chicago',
    'US/Mountain': 'America/Denver',
    'US/Pacific': 'America/Los_Angeles',
    'US/Alaska': 'America/Anchorage',
    'US/Hawaii': 'Pacific/Honolulu',
    'GMT': 'Etc/GMT',
    'UTC': 'Etc/UTC',
    'Europe/Kiev': 'Europe/Kyiv',
    'Pacific/Ponape': 'Pacific/Pohnpei',
    'Pacific/Truk': 'Pacific/Chuuk',
  };

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  NotificationActionCallback? onAction;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (!isSupported || _initialized) return;
    tz.initializeTimeZones();
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _handleNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    _initialized = true;
  }

  Future<void> _handleNotificationResponse(NotificationResponse response) async {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

    try {
      final decoded = jsonDecode(payload);
      if (decoded is List && decoded.length >= 4) {
        final medicineId = decoded[0].toString();
        final medicineName = decoded[1].toString();
        final dosage = decoded[2].toString();
        final scheduledTime = decoded[3].toString();
        final actionId = response.actionId ?? '';
        final soundIndex = medicineId == 'test' ? 4 : 5;
        final reminderSound = decoded.length > soundIndex
            ? decoded[soundIndex].toString()
            : 'Default';

        if (actionId == kActionSnooze) {
          await stopAlarmRingtone();
          await scheduleSnoozeNotification(
            medicineId: medicineId,
            medicineName: medicineName,
            dosage: dosage,
            scheduledTime: scheduledTime,
            reminderSound: reminderSound,
          );
        } else if (actionId == kActionMarkTaken) {
          await stopAlarmRingtone();
        }

        if (onAction != null) {
          await onAction!(
            actionId: actionId,
            medicineId: medicineId,
            medicineName: medicineName,
            dosage: dosage,
            scheduledTime: scheduledTime,
          );
        }
      }
    } catch (error) {
      debugPrint('Error handling notification response: $error');
    }
  }

  Future<bool> requestPermissions() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission() ?? false;
      if (granted) {
        try {
          await android.requestExactAlarmsPermission();
        } on PlatformException catch (error) {
          // Scheduling can fall back to an inexact alarm.
          debugPrint('Unable to request exact alarms: $error');
        }
      }
      return granted;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
  }

  Future<bool> areNotificationsEnabled() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final settings = await ios?.checkPermissions();
    return settings?.isEnabled ?? false;
  }

  Future<bool> canScheduleExactAlarms() async {
    if (!isSupported) return false;
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return true;
    try {
      return await android.canScheduleExactNotifications() ?? false;
    } on MissingPluginException {
      return true;
    } on PlatformException catch (error) {
      debugPrint('Unable to check exact alarm permission: $error');
      return false;
    }
  }

  int notificationIdForDose(String medicineId, String scheduledTime) {
    var id = 0;
    for (final unit in '$medicineId:$scheduledTime'.codeUnits) {
      id = (31 * id + unit) & 0x7fffffff;
    }
    return id;
  }

  int snoozeNotificationIdForDose(String medicineId, String scheduledTime) {
    return ('snooze:$medicineId:$scheduledTime'.hashCode) & 0x7fffffff;
  }

  /// Stops any active ringing alarm sound and cancels both the active
  /// notification and any snoozed alarm for the given medicine dose.
  Future<void> cancelDoseAlarm(String medicineId, String scheduledTime) async {
    await stopAlarmRingtone();
    if (!isSupported) return;
    await init();
    await _plugin.cancel(notificationIdForDose(medicineId, scheduledTime));
    await _plugin.cancel(snoozeNotificationIdForDose(medicineId, scheduledTime));
  }

  Future<void> syncReminders(
    List<Medicine> medicines, {
    bool restore = false,
    String reminderSound = 'Default',
    Set<String> skipTodayKeys = const {},
  }) async {
    await init();
    if (medicines.isEmpty) {
      await _plugin.cancelAll();
      return;
    }

    final location = await _deviceTimeZone();
    if (location != null) {
      tz.setLocalLocation(location);
    }
    final now = location == null ? DateTime.now() : tz.TZDateTime.now(location);
    final todayDate = DateTime(now.year, now.month, now.day);

    final desired = <int, (Medicine, String)>{};

    final sorted = [...medicines]..sort((a, b) => a.id.compareTo(b.id));
    for (final medicine in sorted) {
      if (!medicine.isActive) continue;
      // Do not schedule reminders for expired medicines.
      final endDate = DateTime(
        medicine.endDate.year,
        medicine.endDate.month,
        medicine.endDate.day,
      );
      if (endDate.isBefore(todayDate)) continue;

      for (final time in medicine.reminderTimes.toSet()) {
        // Use the same IDs across launches, and resolve collisions locally.
        var id = notificationIdForDose(medicine.id, time);
        while (desired.containsKey(id)) {
          id = (id + 1) & 0x7fffffff;
        }
        desired[id] = (medicine, time);
      }
    }

    // Remove pending reminders for deleted, paused, expired, or edited medicines,
    // including alarms created by earlier versions of the app.
    final pending = {
      for (final request in await _plugin.pendingNotificationRequests())
        request.id: request.payload,
    };
    for (final id in pending.keys) {
      if (!desired.containsKey(id)) {
        await _plugin.cancel(id);
      }
    }

    Object? firstError;
    for (final entry in desired.entries) {
      final (medicine, time) = entry.value;
      try {
        final startKey = _dateKey(medicine.startDate);
        final endKey = _dateKey(medicine.endDate);
        final payload = jsonEncode([
          medicine.id,
          medicine.name,
          medicine.dosage,
          time,
          location?.name ?? now.timeZoneOffset.inMinutes,
          reminderSound,
          startKey,
          endKey,
        ]);
        final skipToday = skipTodayKeys.contains('${medicine.id}|$time');
        // An inexact alarm may still be pending after its requested time.
        if (!restore && !skipToday && pending[entry.key] == payload) continue;

        final parts = time.split(':');
        if (parts.length != 2) continue;
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour == null || minute == null) continue;

        final startDateOnly = DateTime(
          medicine.startDate.year,
          medicine.startDate.month,
          medicine.startDate.day,
        );
        final baseDate = startDateOnly.isAfter(todayDate)
            ? startDateOnly
            : todayDate;

        tz.TZDateTime atDate(DateTime day) {
          if (location != null) {
            return tz.TZDateTime(
              location,
              day.year,
              day.month,
              day.day,
              hour,
              minute,
            );
          }
          // Keep the device's current offset if its zone is unavailable.
          final date = DateTime(day.year, day.month, day.day, hour, minute);
          return tz.TZDateTime.from(date, tz.UTC);
        }

        var scheduled = atDate(baseDate);
        if (!scheduled.isAfter(now) ||
            (skipToday &&
                baseDate.year == todayDate.year &&
                baseDate.month == todayDate.month &&
                baseDate.day == todayDate.day)) {
          scheduled = atDate(baseDate.add(const Duration(days: 1)));
        }

        await _schedule(
          entry.key,
          medicine,
          scheduled,
          payload,
          reminderSound: reminderSound,
        );
      } catch (error) {
        firstError ??= error;
      }
    }
    if (firstError != null) throw firstError;
  }

  Future<void> sendTestNotification({
    String reminderSound = 'Default',
  }) async {
    await init();
    final details = _notificationDetails(reminderSound: reminderSound);
    await _plugin.show(
      999001,
      'Medicine Reminder Test',
      'Your medicine alarms are working properly ($reminderSound).',
      details,
      payload: jsonEncode([
        'test',
        'Test Medicine',
        '1 tablet',
        'now',
        reminderSound,
      ]),
    );
  }

  Future<void> scheduleSnoozeNotification({
    required String medicineId,
    required String medicineName,
    required String dosage,
    required String scheduledTime,
    String reminderSound = 'Default',
    int minutes = 10,
  }) async {
    await init();
    final location = await _deviceTimeZone();
    final now = location == null ? tz.TZDateTime.now(tz.UTC) : tz.TZDateTime.now(location);
    final snoozeAt = now.add(Duration(minutes: minutes));
    final snoozeId = snoozeNotificationIdForDose(medicineId, scheduledTime);
    final payload = jsonEncode([
      medicineId,
      medicineName,
      dosage,
      scheduledTime,
      location?.name ?? now.timeZoneOffset.inMinutes,
      reminderSound,
    ]);

    Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
      snoozeId,
      'Snoozed: $medicineName',
      '$dosage (originally scheduled for $scheduledTime)',
      snoozeAt,
      _notificationDetails(reminderSound: reminderSound),
      androidScheduleMode: mode,
      payload: payload,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    try {
      await schedule(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException catch (error) {
      if (error.code != 'exact_alarms_not_permitted') rethrow;
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  Future<tz.Location?> _deviceTimeZone() async {
    try {
      final rawName = await _device.invokeMethod<String>('getTimeZone');
      if (rawName == null || rawName.isEmpty) return null;
      final normalized = _legacyTimeZoneAliases[rawName] ?? rawName;
      return tz.timeZoneDatabase.locations[normalized] ??
          tz.timeZoneDatabase.locations[rawName];
    } on MissingPluginException {
      return null;
    } on PlatformException catch (error) {
      debugPrint('Unable to read the device time zone: $error');
      return null;
    }
  }

  Future<({bool supported, String? email})> pickDeviceGoogleAccount() async {
    try {
      final email = await _device.invokeMethod<String>('pickGoogleAccount');
      return (supported: true, email: email);
    } on MissingPluginException {
      return (supported: false, email: null);
    } on PlatformException catch (error) {
      debugPrint('Unable to open Google account picker: $error');
      return (supported: false, email: null);
    }
  }

  Future<void> startAlarmRingtone({String reminderSound = 'Default'}) async {
    try {
      await _device.invokeMethod<bool>(
        'startAlarmRingtone',
        <String, Object?>{'sound': reminderSound},
      );
    } on MissingPluginException {
      // Unsupported platform (web/desktop/tests)
    } on PlatformException catch (error) {
      debugPrint('Unable to start alarm ringtone: $error');
    }
  }

  Future<void> stopAlarmRingtone() async {
    try {
      await _device.invokeMethod<bool>('stopAlarmRingtone');
    } on MissingPluginException {
      // Unsupported platform
    } on PlatformException catch (error) {
      debugPrint('Unable to stop alarm ringtone: $error');
    }
  }

  Future<void> openExactAlarmSettings() async {
    try {
      await _device.invokeMethod<bool>('openExactAlarmSettings');
    } on MissingPluginException {
      // Unsupported platform
    } on PlatformException catch (error) {
      debugPrint('Unable to open exact alarm settings: $error');
    }
  }

  Future<void> openNotificationSettings() async {
    try {
      await _device.invokeMethod<bool>('openNotificationSettings');
    } on MissingPluginException {
      // Unsupported platform
    } on PlatformException catch (error) {
      debugPrint('Unable to open notification settings: $error');
    }
  }

  NotificationDetails _notificationDetails({
    String reminderSound = 'Default',
  }) {
    final isSilent = reminderSound == 'Silent';
    final isChime = reminderSound == 'Soft Chime';
    final isInsistentAlarm = !isSilent && !isChime;

    // Versioned channel IDs guarantee Android applies alarm importance,
    // looping sound, and vibration instead of reusing old cached channels.
    final channelId = switch (reminderSound) {
      'Silent' => 'medicine_alarm_v2_silent',
      'Alert Beep' => 'medicine_alarm_v2_alert',
      'Soft Chime' => 'medicine_alarm_v2_chime',
      _ => 'medicine_alarm_v2_default',
    };

    final channelName = switch (reminderSound) {
      'Silent' => 'Medicine Alarm (Silent)',
      'Alert Beep' => 'Medicine Alarm (Loud Alert)',
      'Soft Chime' => 'Medicine Alarm (Soft Chime)',
      _ => 'Medicine Alarms',
    };

    final audioUsage = isChime
        ? AudioAttributesUsage.notification
        : AudioAttributesUsage.alarm;

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'High-priority looping alarms for scheduled medicines',
        importance: Importance.max,
        priority: Priority.max,
        playSound: !isSilent,
        enableVibration: !isSilent,
        vibrationPattern: isSilent
            ? null
            : Int64List.fromList(const <int>[0, 800, 400, 800, 400, 800]),
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        fullScreenIntent: true,
        ongoing: isInsistentAlarm,
        autoCancel: !isInsistentAlarm,
        timeoutAfter: isInsistentAlarm ? 600000 : null,
        additionalFlags: isInsistentAlarm
            ? Int32List.fromList(const <int>[4]) // FLAG_INSISTENT: loops alarm sound
            : null,
        audioAttributesUsage: audioUsage,
        actions: const <AndroidNotificationAction>[
          AndroidNotificationAction(
            kActionMarkTaken,
            'Mark Taken',
            showsUserInterface: true,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            kActionSnooze,
            'Snooze 10m',
            showsUserInterface: false,
            cancelNotification: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: !isSilent,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }

  Future<void> _schedule(
    int id,
    Medicine medicine,
    tz.TZDateTime time,
    String payload, {
    String reminderSound = 'Default',
  }) async {
    final details = _notificationDetails(reminderSound: reminderSound);

    Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
      id,
      'Time for your medicine!',
      '${medicine.name} - ${medicine.dosage}',
      time,
      details,
      androidScheduleMode: mode,
      payload: payload,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    try {
      await schedule(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException catch (error) {
      if (error.code != 'exact_alarms_not_permitted') rethrow;
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  Future<void> cancelAllNotifications() async {
    await init();
    await _plugin.cancelAll();
  }

  String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
