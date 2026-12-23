import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:medicine_reminder_app/models/medicine.dart';
import 'package:medicine_reminder_app/providers/medicine_provider.dart';
import 'package:medicine_reminder_app/repositories/medicine_repository.dart';
import 'package:medicine_reminder_app/services/notification_service.dart';
import 'package:medicine_reminder_app/services/storage_service.dart';
import 'package:medicine_reminder_app/screens/medicines/add_edit_medicine_screen.dart';
import 'package:medicine_reminder_app/screens/auth/login_screen.dart';
import 'package:medicine_reminder_app/screens/auth/otp_verification_screen.dart';
import 'package:medicine_reminder_app/widgets/custom_button.dart';

class _NoopMedicineProvider extends MedicineProvider {
  Medicine? lastAdded;

  _NoopMedicineProvider({required super.repository});

  @override
  Future<void> addMedicine(Medicine medicine) async {
    lastAdded = medicine;
  }

  @override
  Future<void> loadData({bool restoreReminders = false}) async {}
}

void main() {
  testWidgets('Smart Medicine Scanner entry point renders in Add Medicine screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final storage = StorageService();
    final notifications = NotificationService();
    final repository = MedicineRepository(storage: storage, notifications: notifications);
    final provider = MedicineProvider(repository: repository);

    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: AddEditMedicineScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Smart Medicine Scanner banner and options are rendered
    expect(find.text('Smart Medicine Scanner'), findsOneWidget);
    expect(find.text('Scan Medicine\nPackage'), findsOneWidget);
    expect(find.text('Scan Doctor\'s\nPrescription'), findsOneWidget);
  });

  testWidgets('Autocomplete suggestion list renders without ListTile Material error', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final storage = StorageService();
    final notifications = NotificationService();
    final repository = MedicineRepository(storage: storage, notifications: notifications);
    final provider = MedicineProvider(repository: repository);

    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: AddEditMedicineScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final nameField = find.widgetWithText(TextFormField, 'Medicine Name *');
    await tester.tap(nameField);
    await tester.enterText(nameField, 'Para');
    await tester.pumpAndSettle();

    expect(find.text('Paracetamol'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Adding a new medicine reads dosage controller before save', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final storage = StorageService();
    final notifications = NotificationService();
    final repository = MedicineRepository(storage: storage, notifications: notifications);
    final provider = _NoopMedicineProvider(repository: repository);

    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: AddEditMedicineScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Medicine Name *'),
      'Paracetamol',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dosage *'),
      '500 mg',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final submitButton = find.byType(CustomButton);
    await tester.ensureVisible(submitButton);
    await tester.pumpAndSettle();
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(provider.lastAdded, isNotNull);
    expect(provider.lastAdded!.name, 'Paracetamol');
    expect(provider.lastAdded!.dosage, '500 mg');
  });

  testWidgets('LoginScreen renders all working sign-in methods', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final storage = StorageService();
    final notifications = NotificationService();
    final repository = MedicineRepository(storage: storage, notifications: notifications);
    final provider = MedicineProvider(repository: repository);

    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Facebook'), findsOneWidget);
    expect(find.text('Continue with X'), findsOneWidget);
    expect(find.text('Continue with Mobile'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
  });

  testWidgets('Google sign-in uses native Android account picker and requires OTP screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    const device = MethodChannel('medicine_reminder/device');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(device, (call) async {
      if (call.method == 'pickGoogleAccount') {
        return 'prem.joshi@gmail.com';
      }
      return null;
    });
    addTearDown(
      () => binding.defaultBinaryMessenger.setMockMethodCallHandler(device, null),
    );

    final storage = StorageService();
    final notifications = NotificationService();
    final repository = MedicineRepository(storage: storage, notifications: notifications);
    final provider = _NoopMedicineProvider(repository: repository);

    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    // OTP screen appears and NEVER displays the secret OTP code on screen.
    expect(find.text('OTP Verification'), findsOneWidget);
    expect(find.textContaining('Verification OTP: '), findsNothing);
    expect(provider.isLoggedIn, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OtpVerificationScreen delivers OTP via email sender without displaying it and verifies correctly', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final storage = StorageService();
    final notifications = NotificationService();
    final repository = MedicineRepository(storage: storage, notifications: notifications);
    final provider = _NoopMedicineProvider(repository: repository);
    String? sentCode;
    String? sentTo;
    bool? verifiedResult;

    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  verifiedResult = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OtpVerificationScreen(
                        identifier: 'google:prem.joshi@gmail.com',
                        destinationLabel: 'prem.joshi@gmail.com',
                        providerLabel: 'Google',
                        emailSenderOverride: ({
                          required String recipientEmail,
                          required String otpCode,
                          required String providerLabel,
                        }) async {
                          sentTo = recipientEmail;
                          sentCode = otpCode;
                        },
                      ),
                    ),
                  );
                },
                child: const Text('Start OTP'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start OTP'));
    await tester.pumpAndSettle();

    expect(sentTo, 'prem.joshi@gmail.com');
    expect(sentCode, isNotNull);
    expect(sentCode!.length, 6);
    // Security check: OTP code is NEVER shown on screen!
    expect(find.textContaining(sentCode!), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, sentCode!);
    await tester.tap(find.text('Verify & Continue'));
    await tester.pumpAndSettle();

    expect(verifiedResult, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Fallback social sign-in dialog closes cleanly without disposing controllers early', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final storage = StorageService();
    final notifications = NotificationService();
    final repository = MedicineRepository(storage: storage, notifications: notifications);
    final provider = _NoopMedicineProvider(repository: repository);

    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue with Facebook'));
    await tester.tap(find.text('Continue with Facebook'));
    await tester.pumpAndSettle();

    expect(find.text('Display Name'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('OTP Verification'), findsOneWidget);
    expect(find.textContaining('Verification OTP: '), findsNothing);
    expect(provider.isLoggedIn, isFalse);
    expect(tester.takeException(), isNull);
  });
}
