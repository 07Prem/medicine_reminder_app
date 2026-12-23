import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:medicine_reminder_app/models/medicine.dart';
import 'package:medicine_reminder_app/models/medicine_intake.dart';
import 'package:medicine_reminder_app/services/storage_service.dart';
import 'package:medicine_reminder_app/repositories/medicine_repository.dart';
import 'package:medicine_reminder_app/providers/medicine_provider.dart';
import 'package:medicine_reminder_app/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mock NotificationService
class MockNotificationService extends NotificationService {
  List<Medicine> scheduled = [];
  int permissionRequests = 0;
  String lastSound = 'Default';
  int testNotificationsSent = 0;
  final List<String> cancelledDoses = [];

  @override
  bool get isSupported => true;

  @override
  Future<void> cancelDoseAlarm(String medicineId, String scheduledTime) async {
    cancelledDoses.add('$medicineId|$scheduledTime');
  }

  @override
  Future<bool> requestPermissions() async {
    permissionRequests++;
    return true;
  }

  @override
  Future<bool> areNotificationsEnabled() async => true;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> syncReminders(
    List<Medicine> medicines, {
    bool restore = false,
    String reminderSound = 'Default',
    Set<String> skipTodayKeys = const {},
  }) async {
    scheduled = medicines;
    lastSound = reminderSound;
  }

  @override
  Future<void> sendTestNotification({
    String reminderSound = 'Default',
  }) async {
    testNotificationsSent++;
    lastSound = reminderSound;
  }

  @override
  Future<void> cancelAllNotifications() async {
    scheduled = [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Initialize FFI for local SQLite tests
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Add Medicine Flow and Provider Retrieval Test', () async {
    final storage = StorageService();
    final notifications = MockNotificationService();
    final repository = MedicineRepository(
      storage: storage,
      notifications: notifications,
    );
    final provider = MedicineProvider(repository: repository);

    // Initial state check
    await provider.loadData();
    // Clear any leftover data from previous runs
    await provider.clearAllData();
    expect(provider.medicines.isEmpty, true);

    final testMed = Medicine(
      id: 'test-uuid-123',
      name: 'Aspirin',
      dosage: '100mg',
      type: 'Tablet',
      frequency: 'Once a day',
      reminderTimes: ['09:00'],
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 5)),
      createdAt: DateTime.now(),
    );

    // Add medicine
    await provider.addMedicine(testMed);

    // Verify it is loaded in the provider
    expect(provider.medicines.length, 1);
    expect(provider.medicines.first.name, 'Aspirin');
    expect(notifications.scheduled.single.id, testMed.id);
    expect(notifications.permissionRequests, 1);

    await provider.setReminderSound('Silent');
    expect(notifications.lastSound, 'Silent');

    final testError = await provider.sendTestNotification();
    expect(testError, isNull);
    expect(notifications.testNotificationsSent, 1);
    expect(notifications.permissionRequests, 2);

    await provider.setNotificationsEnabled(false);
    expect(notifications.scheduled, isEmpty);
    await provider.updateMedicine(testMed.copyWith(reminderTimes: ['10:00']));
    expect(notifications.scheduled, isEmpty);

    await provider.setNotificationsEnabled(true);
    expect(notifications.scheduled.single.reminderTimes, ['10:00']);
    expect(notifications.permissionRequests, 3);

    await provider.toggleMedicineActive(provider.medicines.single);
    expect(notifications.scheduled, isEmpty);
    await provider.toggleMedicineActive(provider.medicines.single);
    expect(notifications.scheduled.single.id, testMed.id);

    notifications.scheduled = [];
    await provider.loadData(restoreReminders: true);
    expect(notifications.scheduled.single.id, testMed.id);
    expect(notifications.permissionRequests, 3);

    await provider.deleteMedicine(testMed.id);
    expect(notifications.scheduled, isEmpty);

    // Clean up
    await provider.clearAllData();
  });

  test('Local Auth Flows: email with colon password, legacy upgrade, Google, Mobile OTP, reset password', () async {
    final storage = StorageService();
    final notifications = MockNotificationService();
    final repository = MedicineRepository(
      storage: storage,
      notifications: notifications,
    );
    final provider = MedicineProvider(repository: repository);

    // 1. Register & login with colon in both name and password
    await provider.register('Dr: Jane Doe', 'jane+med@example.health', 'pass:word123');
    final loggedIn = await provider.login('jane+med@example.health', 'pass:word123');
    expect(loggedIn, isTrue);
    expect(provider.currentUserName, 'Dr: Jane Doe');
    await provider.logout();
    expect(provider.isLoggedIn, isFalse);

    // 2. Reset password locally and sign in with new password
    await provider.resetPasswordLocally(
      email: 'jane+med@example.health',
      newPassword: 'newPassword!99',
    );
    expect(await provider.login('jane+med@example.health', 'newPassword!99'), isTrue);
    await provider.logout();

    // 3. Legacy plaintext "name:password" entry still logs in and upgrades
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_legacy@example.com', 'Legacy User:secret123');
    expect(await provider.login('legacy@example.com', 'secret123'), isTrue);
    expect(provider.currentUserName, 'Legacy User');
    expect(prefs.getString('user_legacy@example.com'), contains('passwordHash'));
    await provider.logout();

    // 4. Google local sign-in
    await provider.loginWithSocialProvider(
      provider: 'Google',
      email: 'google.user@gmail.com',
      name: 'Google User',
    );
    expect(provider.isLoggedIn, isTrue);
    expect(provider.currentAuthProvider, 'google');
    await provider.logout();

    // 5. Mobile OTP generation & verification
    final otp = provider.sendLocalOtp('9876543210');
    expect(otp.length, 6);
    expect(
      () => provider.verifyLocalOtpAndLogin(phoneNumber: '9876543210', otp: '000000'),
      throwsException,
    );
    expect(
      await provider.verifyLocalOtpAndLogin(phoneNumber: '9876543210', otp: otp),
      isTrue,
    );
    expect(provider.currentAuthProvider, 'mobile');
    expect(provider.currentUserEmail, '+919876543210');
  });

  test('Medicine and MedicineIntake copyWith properly clear nullable fields', () {
    final now = DateTime.now();
    final med = Medicine(
      id: 'm1',
      name: 'Vitamin D',
      dosage: '1000 IU',
      type: 'Capsule',
      frequency: 'Once a day',
      reminderTimes: ['08:00'],
      startDate: now,
      endDate: now.add(const Duration(days: 10)),
      notes: 'With meal',
      instructions: 'After food',
      quantity: 30,
      imagePath: 'photo.jpg',
      createdAt: now,
    );

    final cleared = med.copyWith(
      notes: null,
      instructions: null,
      quantity: null,
      imagePath: null,
    );
    expect(cleared.notes, isNull);
    expect(cleared.instructions, isNull);
    expect(cleared.quantity, isNull);
    expect(cleared.imagePath, isNull);

    final intake = MedicineIntake(
      id: 'i1',
      medicineId: 'm1',
      medicineName: 'Vitamin D',
      dosage: '1000 IU',
      scheduledTime: '08:00',
      actualTime: now,
      status: 'taken',
      date: '2026-12-23',
    );
    final resetIntake = intake.copyWith(status: 'pending', actualTime: null);
    expect(resetIntake.actualTime, isNull);
    expect(resetIntake.status, 'pending');
  });

  test('Multi-user isolation: logging out and switching accounts never leaks medicines or progress', () async {
    final storage = StorageService();
    final notifications = MockNotificationService();
    final repository = MedicineRepository(
      storage: storage,
      notifications: notifications,
    );
    final provider = MedicineProvider(repository: repository);
    await provider.clearAllData();

    // User A signs in with Google, adds a medicine, and marks it taken
    await provider.loginWithSocialProvider(
      provider: 'Google',
      email: 'alice@gmail.com',
      name: 'Alice',
    );
    final now = DateTime.now();
    await provider.addMedicine(
      Medicine(
        id: 'alice-med-1',
        name: 'Alice Medicine',
        dosage: '500 mg',
        type: 'Tablet',
        frequency: 'Once a day',
        reminderTimes: ['09:00'],
        startDate: now,
        endDate: now.add(const Duration(days: 5)),
        createdAt: now,
      ),
    );
    expect(provider.medicines.length, 1);
    expect(provider.todayIntakes.length, 1);
    await provider.recordIntakeStatus(provider.todayIntakes.first, 'taken');
    expect(provider.todayProgress, 1.0);
    expect(notifications.cancelledDoses, contains('alice-med-1|09:00'));

    // User A logs out -> state clears immediately
    await provider.logout();
    expect(provider.isLoggedIn, isFalse);
    expect(provider.medicines, isEmpty);
    expect(provider.todayIntakes, isEmpty);
    expect(provider.historyIntakes, isEmpty);
    expect(provider.todayProgress, 0.0);

    // User B signs in -> must NOT see Alice's medicine or progress
    await provider.loginWithSocialProvider(
      provider: 'Google',
      email: 'bob@gmail.com',
      name: 'Bob',
    );
    expect(provider.medicines, isEmpty);
    expect(provider.todayIntakes, isEmpty);
    expect(provider.historyIntakes, isEmpty);
    expect(provider.todayProgress, 0.0);

    // Bob adds his own medicine
    await provider.addMedicine(
      Medicine(
        id: 'bob-med-1',
        name: 'Bob Medicine',
        dosage: '250 mg',
        type: 'Capsule',
        frequency: 'Once a day',
        reminderTimes: ['10:00'],
        startDate: now,
        endDate: now.add(const Duration(days: 5)),
        createdAt: now,
      ),
    );
    expect(provider.medicines.length, 1);
    expect(provider.medicines.first.name, 'Bob Medicine');

    // Saved Google accounts chooser returns both Alice and Bob
    final googleAccounts = await provider.getSavedAccounts(provider: 'Google');
    expect(googleAccounts.map((a) => a.identifier), containsAll(['alice@gmail.com', 'bob@gmail.com']));

    // Alice logs back in -> still sees only Alice Medicine with 100% progress
    await provider.logout();
    await provider.loginWithSocialProvider(
      provider: 'Google',
      email: 'alice@gmail.com',
      name: 'Alice',
    );
    expect(provider.medicines.length, 1);
    expect(provider.medicines.first.name, 'Alice Medicine');
    expect(provider.todayProgress, 1.0);

    // Clean up both test accounts
    await provider.clearAllData();
    await provider.logout();
    await provider.loginWithSocialProvider(
      provider: 'Google',
      email: 'bob@gmail.com',
      name: 'Bob',
    );
    await provider.clearAllData();
    await provider.logout();
  });
}
