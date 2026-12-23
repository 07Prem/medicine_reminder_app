import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'core/theme/app_theme.dart';
import 'providers/medicine_provider.dart';
import 'repositories/medicine_repository.dart';
import 'screens/alarm/alarm_ringing_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase initialization skipped: $e');
    }
  }

  final storageService = StorageService();
  final notificationService = NotificationService();
  final medicineRepository = MedicineRepository(
    storage: storageService,
    notifications: notificationService,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<MedicineRepository>.value(value: medicineRepository),
        ChangeNotifierProvider<MedicineProvider>(
          create: (context) =>
              MedicineProvider(repository: medicineRepository)
                ..loadData(restoreReminders: true),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();
  ActiveAlarmEvent? _shownAlarm;
  bool _alarmRouteOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MedicineProvider>().startForegroundAlarmMonitor();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final provider = context.read<MedicineProvider>();
      provider.refreshRemindersOnResume();
      provider.checkDueForegroundAlarms();
    }
  }

  void _maybeShowAlarmScreen(MedicineProvider provider) {
    final alarm = provider.activeAlarm;
    if (alarm == null) {
      _shownAlarm = null;
      return;
    }
    if (identical(alarm, _shownAlarm) || _alarmRouteOpen) return;
    _shownAlarm = alarm;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = _navigatorKey.currentState;
      if (navigator == null || !mounted || _alarmRouteOpen) return;
      _alarmRouteOpen = true;
      navigator
          .push<void>(
            MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (ctx) => AlarmRingingScreen(
                medicineName: alarm.medicineName,
                dosage: alarm.dosage,
                scheduledTime: alarm.scheduledTime,
                isTest: alarm.isTest,
                onMarkTaken: () {
                  navigator.pop();
                  provider.markActiveAlarmTaken();
                },
                onSnooze: () {
                  navigator.pop();
                  provider.snoozeActiveAlarm(minutes: 10);
                },
                onDismiss: () {
                  navigator.pop();
                  provider.dismissActiveAlarm();
                },
              ),
            ),
          )
          .whenComplete(() {
            _alarmRouteOpen = false;
          });
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MedicineProvider>(context);
    _maybeShowAlarmScreen(provider);

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Medicine Reminder',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: provider.themeMode,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
