import '../models/medicine.dart';
import '../models/medicine_intake.dart';
import '../models/app_image.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MedicineRepository {
  final StorageService storage;
  final NotificationService notifications;
  Future<void> _reminderSync = Future.value();
  String? reminderWarning;
  String activeUserId = '';

  MedicineRepository({required this.storage, required this.notifications});

  // --- MEDICINE ACTIONS ---

  Future<List<Medicine>> getMedicines() async {
    return await storage.getMedicines(userId: activeUserId);
  }

  Future<void> addMedicine(Medicine medicine) async {
    final scoped = medicine.userId.isEmpty && activeUserId.isNotEmpty
        ? medicine.copyWith(userId: activeUserId)
        : medicine;
    await storage.insertMedicine(scoped);
    await refreshReminders();
  }

  Future<void> updateMedicine(Medicine medicine) async {
    final scoped = medicine.userId.isEmpty && activeUserId.isNotEmpty
        ? medicine.copyWith(userId: activeUserId)
        : medicine;
    await storage.updateMedicine(scoped);
    await refreshReminders();
  }

  Future<void> deleteMedicine(String id) async {
    await storage.deleteMedicine(id);
    await refreshReminders();
  }

  Future<AppImage?> loadImage(String relativePath) async {
    return await storage.loadImage(relativePath);
  }

  Future<String?> saveImage(String medicineId, XFile xFile) async {
    return await storage.saveImage(medicineId, xFile);
  }

  Future<void> deleteImage(String? relativePath) async {
    await storage.deleteImage(relativePath);
  }

  Future<void> toggleMedicineActive(Medicine medicine) async {
    final updated = medicine.copyWith(isActive: !medicine.isActive);
    await storage.updateMedicine(updated);
    await refreshReminders();
  }

  // --- INTAKE HISTORY ACTIONS ---

  Future<List<MedicineIntake>> getIntakesForDate(DateTime date) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    return await storage.getIntakes(dateStr, userId: activeUserId);
  }

  Future<List<MedicineIntake>> getAllIntakes() async {
    return await storage.getAllIntakes(userId: activeUserId);
  }

  Future<void> addIntake(MedicineIntake intake) async {
    final scoped = intake.userId.isEmpty && activeUserId.isNotEmpty
        ? intake.copyWith(userId: activeUserId)
        : intake;
    await storage.insertIntake(scoped);
  }

  Future<void> updateIntake(MedicineIntake intake) async {
    final scoped = intake.userId.isEmpty && activeUserId.isNotEmpty
        ? intake.copyWith(userId: activeUserId)
        : intake;
    await storage.updateIntake(scoped);
  }

  // --- DANGER ZONE ACTIONS ---

  Future<void> clearHistory() async {
    await storage.clearHistory(userId: activeUserId);
  }

  Future<void> clearAllData() async {
    await storage.clearAllData(userId: activeUserId);
    await refreshReminders();
  }

  Future<void> claimLegacyDataForActiveUser() async {
    if (activeUserId.isNotEmpty) {
      await storage.claimUnownedDataForUser(activeUserId);
    }
  }

  Future<void> refreshReminders({
    bool requestPermissions = false,
    bool restore = false,
  }) {
    if (!notifications.isSupported) return Future.value();

    // Read the current medicines and preferences after any earlier sync finishes.
    return _reminderSync = _reminderSync.then((_) async {
      reminderWarning = null;
      try {
        final prefs = await SharedPreferences.getInstance();
        final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
        final notifKey = activeUserId.isNotEmpty
            ? 'notifications_enabled_$activeUserId'
            : 'notifications_enabled';
        final soundKey = activeUserId.isNotEmpty
            ? 'reminder_sound_$activeUserId'
            : 'reminder_sound';
        final enabled = prefs.getBool(notifKey) ??
            prefs.getBool('notifications_enabled') ??
            true;
        if ((!isLoggedIn && activeUserId.isNotEmpty) || !enabled) {
          await notifications.cancelAllNotifications();
          return;
        }

        final active = (await getMedicines())
            .where(
              (medicine) =>
                  medicine.isActive && medicine.reminderTimes.isNotEmpty,
            )
            .toList();
        const askedKey = 'reminder_permissions_requested';
        if (requestPermissions ||
            (active.isNotEmpty && !(prefs.getBool(askedKey) ?? false))) {
          await notifications.requestPermissions();
          await prefs.setBool(askedKey, true);
        }
        final sound = prefs.getString(soundKey) ??
            prefs.getString('reminder_sound') ??
            'Default';
        if ((active.isNotEmpty || requestPermissions) &&
            !await notifications.areNotificationsEnabled()) {
          reminderWarning =
              'Allow notifications for Medicine Reminder in your phone settings.';
        } else if (active.isNotEmpty &&
            !await notifications.canScheduleExactAlarms()) {
          reminderWarning =
              'Enable "Alarms & reminders" in phone settings for exact alarm timing.';
        }
        final todayIntakes = await getIntakesForDate(DateTime.now());
        final skipTodayKeys = todayIntakes
            .where((i) => i.status == 'taken' || i.status == 'skipped')
            .map((i) => '${i.medicineId}|${i.scheduledTime}')
            .toSet();
        await notifications.syncReminders(
          active,
          restore: restore,
          reminderSound: sound,
          skipTodayKeys: skipTodayKeys,
        );
      } catch (error) {
        debugPrint('Error updating medicine reminders: $error');
        reminderWarning ??=
            'Could not update reminders. Reopen the app to try again.';
      }
    });
  }

  Future<String?> sendTestNotification() async {
    if (!notifications.isSupported) {
      return 'In-app test alarm shown (system alarms run on Android & iOS).';
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final sound = prefs.getString('reminder_sound') ?? 'Default';
      await notifications.requestPermissions();
      if (!await notifications.areNotificationsEnabled()) {
        return 'Notifications are blocked. Please allow notifications in phone settings.';
      }
      await notifications.sendTestNotification(reminderSound: sound);
      return null;
    } catch (error) {
      debugPrint('Error sending test notification: $error');
      return 'Could not send test notification: $error';
    }
  }
}
