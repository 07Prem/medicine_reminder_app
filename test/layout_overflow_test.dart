import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_reminder_app/core/theme/app_theme.dart';
import 'package:medicine_reminder_app/models/medicine.dart';
import 'package:medicine_reminder_app/providers/medicine_provider.dart';
import 'package:medicine_reminder_app/repositories/medicine_repository.dart';
import 'package:medicine_reminder_app/screens/alarm/alarm_ringing_screen.dart';
import 'package:medicine_reminder_app/screens/auth/forgot_password_screen.dart';
import 'package:medicine_reminder_app/screens/auth/login_screen.dart';
import 'package:medicine_reminder_app/screens/auth/mobile_login_screen.dart';
import 'package:medicine_reminder_app/screens/auth/register_screen.dart';
import 'package:medicine_reminder_app/screens/history/history_screen.dart';
import 'package:medicine_reminder_app/screens/home/home_screen.dart';
import 'package:medicine_reminder_app/screens/medicines/add_edit_medicine_screen.dart';
import 'package:medicine_reminder_app/screens/medicines/medicine_details_screen.dart';
import 'package:medicine_reminder_app/screens/medicines/medicines_screen.dart';
import 'package:medicine_reminder_app/screens/scanner/smart_scanner_screen.dart';
import 'package:medicine_reminder_app/screens/settings/settings_screen.dart';
import 'package:medicine_reminder_app/services/notification_service.dart';
import 'package:medicine_reminder_app/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _NoopNotifications extends NotificationService {
  @override
  bool get isSupported => false;

  @override
  Future<bool> requestPermissions() async => true;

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
  }) async {}

  @override
  Future<void> cancelAllNotifications() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late MedicineProvider provider;
  late Medicine sampleMed;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final repository = MedicineRepository(
      storage: StorageService(),
      notifications: _NoopNotifications(),
    );
    provider = MedicineProvider(repository: repository);
    await provider.loadData();
    await provider.clearAllData();
    sampleMed = Medicine(
      id: 'overflow-test-med',
      name: 'Amoxicillin + Clavulanate 625mg Extra Long Name',
      dosage: '1 Tablet (625 mg)',
      type: 'Tablet',
      frequency: 'Four times a day',
      reminderTimes: ['08:00', '12:00', '16:00', '20:00'],
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 10)),
      instructions: 'Take immediately after a full meal with warm water',
      quantity: 40,
      notes: 'Complete the full antibiotic course without skipping doses.',
      createdAt: DateTime.now(),
    );
    await provider.addMedicine(sampleMed);
  });

  Future<void> pumpAtSmallPhone(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(360, 740),
    double textScale = 1.2,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: screen,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('All major screens render without overflow at 360x740 @ 1.2x text', (tester) async {
    final screens = <String, Widget>{
      'HomeScreen': const HomeScreen(),
      'MedicinesScreen': const MedicinesScreen(),
      'MedicineDetailsScreen': MedicineDetailsScreen(medicine: sampleMed),
      'AddEditMedicineScreen': const AddEditMedicineScreen(),
      'HistoryScreen': const HistoryScreen(),
      'SettingsScreen': const SettingsScreen(),
      'SmartScannerScreen': const SmartScannerScreen(),
      'LoginScreen': const LoginScreen(),
      'RegisterScreen': const RegisterScreen(),
      'ForgotPasswordScreen': const ForgotPasswordScreen(),
      'MobileLoginScreen': const MobileLoginScreen(),
      'AlarmRingingScreen': AlarmRingingScreen(
        medicineName: 'Amoxicillin + Clavulanate 625mg',
        dosage: '1 Tablet (625 mg)',
        scheduledTime: '08:00 AM',
        onMarkTaken: () {},
        onSnooze: () {},
        onDismiss: () {},
      ),
    };

    for (final entry in screens.entries) {
      await pumpAtSmallPhone(tester, entry.value);
      expect(tester.takeException(), isNull, reason: '${entry.key} overflowed');
    }
  });
}
