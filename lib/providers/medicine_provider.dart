import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/password_utils.dart';
import '../models/app_image.dart';
import '../models/medicine.dart';
import '../models/medicine_intake.dart';
import '../repositories/medicine_repository.dart';
import '../services/notification_service.dart';

class SavedAccount {
  final String identifier;
  final String name;
  final String provider; // 'email', 'google', 'facebook', 'x', 'mobile'

  const SavedAccount({
    required this.identifier,
    required this.name,
    required this.provider,
  });
}

class ActiveAlarmEvent {
  final String medicineId;
  final String medicineName;
  final String dosage;
  final String scheduledTime;
  final bool isTest;
  final MedicineIntake? intake;

  const ActiveAlarmEvent({
    required this.medicineId,
    required this.medicineName,
    required this.dosage,
    required this.scheduledTime,
    this.isTest = false,
    this.intake,
  });
}

class MedicineProvider extends ChangeNotifier {
  final MedicineRepository _repository;

  List<Medicine> _medicines = [];
  List<MedicineIntake> _todayIntakes = [];
  List<MedicineIntake> _historyIntakes = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  bool _disposed = false;

  // Settings & Auth State
  ThemeMode _themeMode = ThemeMode.light;
  bool _notificationsEnabled = true;
  bool _exactAlarmsAllowed = true;
  String _reminderSound = 'Default';
  String _appDocsDir = '';

  // Auth State
  bool _isLoggedIn = false;
  String? _currentUserEmail;
  String? _currentUserName;
  String? _currentAuthProvider; // 'email', 'google', 'facebook', 'x', 'mobile'

  // Local OTP state (in-memory, expires after 5 minutes, max 5 attempts)
  final Map<String, ({String code, DateTime expiresAt, int attempts})>
      _pendingOtps = {};

  // Foreground Alarm Monitor (works on Android, iOS, Web & Desktop)
  Timer? _alarmTimer;
  final Set<String> _firedAlarmKeys = {};
  final Map<String, DateTime> _snoozedAlarms = {};
  ActiveAlarmEvent? _activeAlarm;

  // Cross-Platform Image Cache
  final Map<String, AppImage> _imageCache = {};

  MedicineProvider({required MedicineRepository repository})
    // ignore: prefer_initializing_formals
    : _repository = repository {
    _repository.notifications.onAction = _handleNotificationAction;
  }

  // Getters
  MedicineRepository get repository => _repository;
  List<Medicine> get medicines => _medicines;
  List<MedicineIntake> get todayIntakes => _todayIntakes;
  List<MedicineIntake> get historyIntakes => _historyIntakes;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get exactAlarmsAllowed => _exactAlarmsAllowed;
  String? get reminderWarning => _repository.reminderWarning;
  String get reminderSound => _reminderSound;
  String get appDocsDir => _appDocsDir;

  bool get isLoggedIn => _isLoggedIn;
  String? get currentUserEmail => _currentUserEmail;
  String? get currentUserName => _currentUserName;
  String? get currentAuthProvider => _currentAuthProvider;
  ActiveAlarmEvent? get activeAlarm => _activeAlarm;

  String get _userKeySuffix =>
      (_currentUserEmail != null && _currentUserEmail!.isNotEmpty)
      ? '_${_currentUserEmail!}'
      : '';

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _alarmTimer?.cancel();
    _repository.notifications.onAction = null;
    super.dispose();
  }

  AppImage? getCachedImage(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) return null;
    return _imageCache[relativePath];
  }

  String? getAbsoluteImagePath(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) return null;
    return '$_appDocsDir/$relativePath';
  }

  // Today's progress: Taken Count / Total Count
  double get todayProgress {
    if (_todayIntakes.isEmpty) return 0.0;
    final takenCount = _todayIntakes.where((i) => i.status == 'taken').length;
    return takenCount / _todayIntakes.length;
  }

  int get takenCount => _todayIntakes.where((i) => i.status == 'taken').length;
  int get totalCount => _todayIntakes.length;

  // Next upcoming reminder for today
  MedicineIntake? get nextUpcomingReminder {
    if (_todayIntakes.isEmpty) return null;

    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final selectedDateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    if (todayStr != selectedDateStr) return null;

    final pendingList = _todayIntakes
        .where((i) => i.status == 'pending')
        .toList();
    if (pendingList.isEmpty) return null;

    pendingList.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

    for (final intake in pendingList) {
      final parts = intake.scheduledTime.split(':');
      if (parts.length != 2) continue;
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour == null || minute == null) continue;
      final intakeTime = DateTime(now.year, now.month, now.day, hour, minute);

      if (intakeTime.isAfter(now)) {
        return intake;
      }
    }

    return null;
  }

  // --- SAVED ACCOUNT CHOOSER ---

  Future<List<SavedAccount>> getSavedAccounts({String? provider}) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedFilter = provider?.trim().toLowerCase();
    final accounts = <SavedAccount>[];

    for (final key in prefs.getKeys()) {
      if (!key.startsWith('user_')) continue;
      final raw = prefs.getString(key);
      if (raw == null) continue;
      final map = _parseStoredUser(raw);
      if (map == null) continue;

      final identifier = key.substring('user_'.length);
      final accountProvider = (map['provider'] as String? ?? 'email')
          .toLowerCase();
      final name = (map['name'] as String?)?.trim().isNotEmpty == true
          ? (map['name'] as String).trim()
          : identifier;

      if (normalizedFilter == null || accountProvider == normalizedFilter) {
        accounts.add(
          SavedAccount(
            identifier: identifier,
            name: name,
            provider: accountProvider,
          ),
        );
      }
    }

    accounts.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return accounts;
  }

  Future<void> removeSavedAccount(String identifier) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_${identifier.trim().toLowerCase()}');
  }

  // --- FOREGROUND ALARM MONITOR ---

  void startForegroundAlarmMonitor() {
    _alarmTimer?.cancel();
    _alarmTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => checkDueForegroundAlarms(),
    );
  }

  void _triggerAlarm(ActiveAlarmEvent event) {
    _activeAlarm = event;
    _repository.notifications.startAlarmRingtone(reminderSound: _reminderSound);
    _safeNotify();
  }

  void checkDueForegroundAlarms() {
    if (!_notificationsEnabled || _activeAlarm != null || _disposed) return;

    final now = DateTime.now();
    final todayKey = DateFormat('yyyy-MM-dd').format(now);

    // 1. Check snoozed alarms first
    for (final entry in List.of(_snoozedAlarms.entries)) {
      if (!entry.value.isAfter(now)) {
        _snoozedAlarms.remove(entry.key);
        final parts = entry.key.split('|');
        if (parts.length >= 2) {
          final medId = parts[0];
          final scheduledTime = parts[1];
          Medicine? med;
          for (final m in _medicines) {
            if (m.id == medId) {
              med = m;
              break;
            }
          }
          if (med != null && med.isActive) {
            _triggerAlarm(
              ActiveAlarmEvent(
                medicineId: med.id,
                medicineName: med.name,
                dosage: med.dosage,
                scheduledTime: scheduledTime,
                intake: _findTodayIntake(med.id, scheduledTime, todayKey),
              ),
            );
            return;
          }
        }
      }
    }

    // 2. Check scheduled alarms due this exact minute
    final currentHHmm = DateFormat('HH:mm').format(now);
    final todayOnly = DateTime(now.year, now.month, now.day);

    for (final med in _medicines) {
      if (!med.isActive) continue;
      final startOnly = DateTime(
        med.startDate.year,
        med.startDate.month,
        med.startDate.day,
      );
      final endOnly = DateTime(
        med.endDate.year,
        med.endDate.month,
        med.endDate.day,
      );
      if (todayOnly.isBefore(startOnly) || todayOnly.isAfter(endOnly)) {
        continue;
      }

      if (!med.reminderTimes.contains(currentHHmm)) continue;

      final fireKey =
          '${_repository.activeUserId}_${med.id}_${todayKey}_$currentHHmm';
      if (_firedAlarmKeys.contains(fireKey)) continue;

      final intake = _findTodayIntake(med.id, currentHHmm, todayKey);
      if (intake != null &&
          (intake.status == 'taken' || intake.status == 'skipped')) {
        continue;
      }

      _firedAlarmKeys.add(fireKey);
      _triggerAlarm(
        ActiveAlarmEvent(
          medicineId: med.id,
          medicineName: med.name,
          dosage: med.dosage,
          scheduledTime: currentHHmm,
          intake: intake,
        ),
      );
      return;
    }
  }

  MedicineIntake? _findTodayIntake(
    String medicineId,
    String scheduledTime,
    String dateStr,
  ) {
    for (final intake in _todayIntakes) {
      if (intake.medicineId == medicineId &&
          intake.scheduledTime == scheduledTime &&
          intake.date == dateStr) {
        return intake;
      }
    }
    return null;
  }

  Future<void> markActiveAlarmTaken() async {
    final alarm = _activeAlarm;
    _activeAlarm = null;
    await _repository.notifications.stopAlarmRingtone();
    _safeNotify();
    if (alarm == null || alarm.isTest) return;
    await _markDoseTaken(
      alarm.medicineId,
      alarm.medicineName,
      alarm.dosage,
      alarm.scheduledTime,
    );
  }

  Future<void> snoozeActiveAlarm({int minutes = 10}) async {
    final alarm = _activeAlarm;
    _activeAlarm = null;
    await _repository.notifications.stopAlarmRingtone();
    _safeNotify();
    if (alarm == null || alarm.isTest) return;

    _snoozedAlarms['${alarm.medicineId}|${alarm.scheduledTime}'] =
        DateTime.now().add(Duration(minutes: minutes));

    if (_repository.notifications.isSupported) {
      await _repository.notifications.scheduleSnoozeNotification(
        medicineId: alarm.medicineId,
        medicineName: alarm.medicineName,
        dosage: alarm.dosage,
        scheduledTime: alarm.scheduledTime,
        reminderSound: _reminderSound,
        minutes: minutes,
      );
    }
  }

  Future<void> dismissActiveAlarm() async {
    _activeAlarm = null;
    await _repository.notifications.stopAlarmRingtone();
    _safeNotify();
  }

  Future<String?> sendTestNotification() async {
    final error = await _repository.sendTestNotification();
    _triggerAlarm(
      ActiveAlarmEvent(
        medicineId: 'test',
        medicineName: 'Test Medicine Alarm',
        dosage: '1 tablet',
        scheduledTime: DateFormat('HH:mm').format(DateTime.now()),
        isTest: true,
      ),
    );
    return error;
  }

  Future<void> openExactAlarmSettings() async {
    await _repository.notifications.openExactAlarmSettings();
  }

  Future<void> openNotificationSettings() async {
    await _repository.notifications.openNotificationSettings();
  }

  Future<void> _handleNotificationAction({
    required String actionId,
    required String medicineId,
    required String medicineName,
    required String dosage,
    required String scheduledTime,
  }) async {
    if (medicineId == 'test') {
      await _repository.notifications.stopAlarmRingtone();
      return;
    }
    if (actionId == kActionMarkTaken) {
      await _repository.notifications.stopAlarmRingtone();
      await _markDoseTaken(medicineId, medicineName, dosage, scheduledTime);
    } else if (actionId == kActionSnooze) {
      await _repository.notifications.stopAlarmRingtone();
      _snoozedAlarms['$medicineId|$scheduledTime'] = DateTime.now().add(
        const Duration(minutes: 10),
      );
    } else {
      final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _triggerAlarm(
        ActiveAlarmEvent(
          medicineId: medicineId,
          medicineName: medicineName,
          dosage: dosage,
          scheduledTime: scheduledTime,
          intake: _findTodayIntake(medicineId, scheduledTime, todayStr),
        ),
      );
    }
  }

  Future<void> _markDoseTaken(
    String medicineId,
    String medicineName,
    String dosage,
    String scheduledTime,
  ) async {
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final userPrefix = _repository.activeUserId.isNotEmpty
        ? '${_repository.activeUserId.hashCode.abs()}_'
        : '';
    final intakeId =
        '$userPrefix${medicineId}_${todayStr}_${scheduledTime.replaceAll(':', '')}';
    final existing = await _repository.getIntakesForDate(DateTime.now());
    MedicineIntake? target;
    for (final i in existing) {
      if (i.medicineId == medicineId && i.scheduledTime == scheduledTime) {
        target = i;
        break;
      }
    }

    if (target != null) {
      await recordIntakeStatus(target, 'taken');
    } else {
      await _repository.addIntake(
        MedicineIntake(
          id: intakeId,
          userId: _repository.activeUserId,
          medicineId: medicineId,
          medicineName: medicineName,
          dosage: dosage,
          scheduledTime: scheduledTime,
          actualTime: DateTime.now(),
          status: 'taken',
          date: todayStr,
        ),
      );
      _todayIntakes = await _repository.getIntakesForDate(_selectedDate);
      _historyIntakes = await _repository.getAllIntakes();
      _safeNotify();
    }
  }

  Future<void> refreshRemindersOnResume() async {
    await _repository.refreshReminders();
    if (_repository.notifications.isSupported) {
      _exactAlarmsAllowed = await _repository.notifications
          .canScheduleExactAlarms();
    }
    _safeNotify();
  }

  // --- ACTIONS ---

  void _clearInMemoryUserData() {
    _medicines = [];
    _todayIntakes = [];
    _historyIntakes = [];
    _imageCache.clear();
    _activeAlarm = null;
    _firedAlarmKeys.clear();
    _snoozedAlarms.clear();
    _selectedDate = DateTime.now();
    _repository.reminderWarning = null;
  }

  Future<void> loadData({bool restoreReminders = false}) async {
    _isLoading = true;
    _safeNotify();

    try {
      await loadSettings();

      // One-time safe migration: only claim unowned v3 rows if someone was
      // already logged in during upgrade.
      final prefs = await SharedPreferences.getInstance();
      if (_isLoggedIn &&
          _repository.activeUserId.isNotEmpty &&
          !(prefs.getBool('v4_user_isolation_migrated') ?? false)) {
        await _repository.claimLegacyDataForActiveUser();
        await prefs.setBool('v4_user_isolation_migrated', true);
      }

      _medicines = await _repository.getMedicines();

      // Load and cache all medicine images for THIS user only
      _imageCache.clear();
      for (final med in _medicines) {
        if (med.imagePath != null && med.imagePath!.isNotEmpty) {
          try {
            final appImage = await _repository.loadImage(med.imagePath!);
            if (appImage != null) {
              _imageCache[med.imagePath!] = appImage;
            }
          } catch (e) {
            debugPrint('Error loading image for ${med.name}: $e');
          }
        }
      }

      await loadIntakesForDate(_selectedDate);
      _historyIntakes = await _repository.getAllIntakes();
    } catch (e) {
      debugPrint('Error loading data: $e');
    } finally {
      _isLoading = false;
      _safeNotify();
    }

    if (restoreReminders) {
      await _repository.refreshReminders(restore: true);
      if (_repository.notifications.isSupported) {
        _exactAlarmsAllowed = await _repository.notifications
            .canScheduleExactAlarms();
      }
      _safeNotify();
    }
  }

  // --- SETTINGS ACTIONS ---

  Future<void> loadSettings() async {
    if (!kIsWeb) {
      try {
        final directory = await getApplicationDocumentsDirectory();
        _appDocsDir = directory.path;
      } catch (e) {
        debugPrint('Error locating application documents: $e');
      }
    }

    try {
      final prefs = await SharedPreferences.getInstance();

      // Load auth state and bind repository to this user's isolated data
      _isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      _currentUserEmail = prefs.getString('current_user_email');
      _currentUserName = prefs.getString('current_user_name');
      _currentAuthProvider = prefs.getString('current_auth_provider');
      _repository.activeUserId = (_isLoggedIn && _currentUserEmail != null)
          ? _currentUserEmail!
          : '';

      final suffix = _userKeySuffix;
      final themeStr =
          prefs.getString('theme_mode$suffix') ??
          prefs.getString('theme_mode') ??
          'light';
      switch (themeStr) {
        case 'light':
          _themeMode = ThemeMode.light;
          break;
        case 'dark':
          _themeMode = ThemeMode.dark;
          break;
        case 'system':
          _themeMode = ThemeMode.system;
          break;
        default:
          _themeMode = ThemeMode.light;
      }
      _notificationsEnabled =
          prefs.getBool('notifications_enabled$suffix') ??
          prefs.getBool('notifications_enabled') ??
          true;
      _reminderSound =
          prefs.getString('reminder_sound$suffix') ??
          prefs.getString('reminder_sound') ??
          'Default';
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
    _safeNotify();
  }

  // --- AUTHENTICATION ACTIONS ---

  Map<String, dynamic>? _parseStoredUser(String raw) {
    if (raw.trimLeft().startsWith('{')) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {}
    }
    final sepIndex = raw.indexOf(':');
    if (sepIndex > 0) {
      return {
        'name': raw.substring(0, sepIndex),
        'legacyPassword': raw.substring(sepIndex + 1),
        'provider': 'email',
      };
    }
    return null;
  }

  Future<void> _activateUserSession(
    SharedPreferences prefs, {
    required String identifier,
    required String name,
    required String provider,
  }) async {
    // Wipe the previous account's in-memory state immediately so it never flashes
    _clearInMemoryUserData();

    _isLoggedIn = true;
    _currentUserEmail = identifier;
    _currentUserName = name;
    _currentAuthProvider = provider;
    _repository.activeUserId = identifier;

    await prefs.setBool('is_logged_in', true);
    await prefs.setString('current_user_email', identifier);
    await prefs.setString('current_user_name', name);
    await prefs.setString('current_auth_provider', provider);
    // Mark migration done so a brand-new user can never inherit legacy unowned rows
    await prefs.setBool('v4_user_isolation_migrated', true);

    // Cancel any alarms left over from the previous account and load ONLY this user's data
    if (_repository.notifications.isSupported) {
      await _repository.notifications.stopAlarmRingtone();
    }
    await loadData(restoreReminders: true);
  }

  /// Validates email & password WITHOUT creating a session yet, so the caller
  /// can complete OTP verification before signing in.
  Future<({String name, String email})> verifyEmailCredentials(
    String email,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedEmail = email.trim().toLowerCase();
    final userKey = 'user_$normalizedEmail';

    final userRaw = prefs.getString(userKey);
    if (userRaw == null) {
      throw Exception(
        'No account found for this email. Please register first.',
      );
    }

    final userMap = _parseStoredUser(userRaw);
    if (userMap == null) {
      throw Exception(
        'Account data could not be read. Please reset your password.',
      );
    }

    final provider = userMap['provider'] as String? ?? 'email';
    final name =
        userMap['name'] as String? ?? normalizedEmail.split('@').first;

    bool passwordOk = false;
    if (userMap.containsKey('passwordHash') && userMap.containsKey('salt')) {
      passwordOk = PasswordUtils.verifyPassword(
        password,
        userMap['salt'] as String,
        userMap['passwordHash'] as String,
      );
    } else if (userMap.containsKey('legacyPassword')) {
      passwordOk = userMap['legacyPassword'] == password;
      if (passwordOk) {
        final salt = PasswordUtils.generateSalt();
        final upgraded = {
          'name': name,
          'email': normalizedEmail,
          'salt': salt,
          'passwordHash': PasswordUtils.hashPassword(password, salt),
          'provider': provider,
        };
        await prefs.setString(userKey, jsonEncode(upgraded));
      }
    } else if (provider != 'email') {
      throw Exception(
        'This account uses ${provider.toUpperCase()} sign-in. Please continue with ${provider.toUpperCase()} or reset your password.',
      );
    }

    if (!passwordOk) {
      throw Exception('Incorrect password. Please try again.');
    }

    return (name: name, email: normalizedEmail);
  }

  Future<bool> login(String email, String password) async {
    try {
      final creds = await verifyEmailCredentials(email, password);
      final prefs = await SharedPreferences.getInstance();
      await _activateUserSession(
        prefs,
        identifier: creds.email,
        name: creds.name,
        provider: 'email',
      );
      return true;
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final normalizedEmail = email.trim().toLowerCase();
      final userKey = 'user_$normalizedEmail';

      if (prefs.containsKey(userKey)) {
        throw Exception('An account with this email already exists.');
      }

      final salt = PasswordUtils.generateSalt();
      final userRecord = {
        'name': name.trim(),
        'email': normalizedEmail,
        'salt': salt,
        'passwordHash': PasswordUtils.hashPassword(password, salt),
        'provider': 'email',
        'createdAt': DateTime.now().toIso8601String(),
      };
      await prefs.setString(userKey, jsonEncode(userRecord));
      return true;
    } catch (e) {
      debugPrint('Registration error: $e');
      rethrow;
    }
  }

  /// Signs in locally with a chosen or newly added social provider account.
  Future<bool> loginWithSocialProvider({
    required String provider,
    required String email,
    required String name,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedProvider = provider.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim().isEmpty
        ? normalizedEmail.split('@').first
        : name.trim();
    final userKey = 'user_$normalizedEmail';

    final existingRaw = prefs.getString(userKey);
    String finalName = trimmedName;
    if (existingRaw == null) {
      final userRecord = {
        'name': trimmedName,
        'email': normalizedEmail,
        'provider': normalizedProvider,
        'createdAt': DateTime.now().toIso8601String(),
      };
      await prefs.setString(userKey, jsonEncode(userRecord));
    } else {
      final existing = _parseStoredUser(existingRaw);
      if (existing != null &&
          (existing['name'] as String?)?.trim().isNotEmpty == true) {
        finalName = (existing['name'] as String).trim();
      }
    }

    await _activateUserSession(
      prefs,
      identifier: normalizedEmail,
      name: finalName,
      provider: normalizedProvider,
    );
    return true;
  }

  /// Generates a 6-digit OTP valid for 5 minutes for any sign-in identifier
  /// (email, Google/Facebook/X account, or mobile number).
  String sendLocalOtpForIdentifier(String identifier) {
    final key = identifier.trim().toLowerCase();
    final random = Random.secure();
    final code = (100000 + random.nextInt(900000)).toString();
    _pendingOtps[key] = (
      code: code,
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      attempts: 0,
    );
    return code;
  }

  /// Verifies a 6-digit OTP with expiry and max-5-attempts protection.
  bool verifyLocalOtpForIdentifier({
    required String identifier,
    required String otp,
  }) {
    final key = identifier.trim().toLowerCase();
    final entry = _pendingOtps[key];
    if (entry == null) {
      throw Exception('Please request a new OTP first.');
    }
    if (DateTime.now().isAfter(entry.expiresAt)) {
      _pendingOtps.remove(key);
      throw Exception('OTP expired. Please request a new one.');
    }
    if (entry.code != otp.trim()) {
      final nextAttempts = entry.attempts + 1;
      if (nextAttempts >= 5) {
        _pendingOtps.remove(key);
        throw Exception(
          'Too many incorrect attempts. Please request a new OTP.',
        );
      }
      _pendingOtps[key] = (
        code: entry.code,
        expiresAt: entry.expiresAt,
        attempts: nextAttempts,
      );
      throw Exception(
        'Invalid OTP code (${5 - nextAttempts} attempts remaining).',
      );
    }

    _pendingOtps.remove(key);
    return true;
  }

  /// Generates a 6-digit local OTP valid for 5 minutes for mobile verification.
  String sendLocalOtp(String phoneNumber) {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'\D'), '');
    return sendLocalOtpForIdentifier(cleanPhone);
  }

  /// Verifies a local OTP and signs the user in with their mobile number.
  Future<bool> verifyLocalOtpAndLogin({
    required String phoneNumber,
    required String otp,
  }) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'\D'), '');
    verifyLocalOtpForIdentifier(identifier: cleanPhone, otp: otp);

    final prefs = await SharedPreferences.getInstance();
    final identifier = '+91$cleanPhone';
    final userKey = 'user_$identifier';
    String displayName = 'User $cleanPhone';

    final existingRaw = prefs.getString(userKey);
    if (existingRaw != null) {
      final existing = _parseStoredUser(existingRaw);
      if (existing != null &&
          (existing['name'] as String?)?.isNotEmpty == true) {
        displayName = existing['name'] as String;
      }
    } else {
      await prefs.setString(
        userKey,
        jsonEncode({
          'name': displayName,
          'phone': identifier,
          'provider': 'mobile',
          'createdAt': DateTime.now().toIso8601String(),
        }),
      );
    }

    await _activateUserSession(
      prefs,
      identifier: identifier,
      name: displayName,
      provider: 'mobile',
    );
    return true;
  }

  /// Resets password for an existing local email account.
  Future<bool> resetPasswordLocally({
    required String email,
    required String newPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedEmail = email.trim().toLowerCase();
    final userKey = 'user_$normalizedEmail';
    final userRaw = prefs.getString(userKey);
    if (userRaw == null) {
      throw Exception('No local account found for this email address.');
    }

    final existing = _parseStoredUser(userRaw) ?? {};
    final name =
        existing['name'] as String? ?? normalizedEmail.split('@').first;
    final salt = PasswordUtils.generateSalt();
    final updated = {
      ...existing,
      'name': name,
      'email': normalizedEmail,
      'salt': salt,
      'passwordHash': PasswordUtils.hashPassword(newPassword, salt),
      'provider': 'email',
      'updatedAt': DateTime.now().toIso8601String(),
    }..remove('legacyPassword');

    await prefs.setString(userKey, jsonEncode(updated));
    return true;
  }

  Future<void> logout() async {
    try {
      // Stop any ringing alarm and cancel the logged-out user's scheduled alarms
      if (_repository.notifications.isSupported) {
        await _repository.notifications.stopAlarmRingtone();
        await _repository.notifications.cancelAllNotifications();
      }

      _clearInMemoryUserData();
      _isLoggedIn = false;
      _currentUserEmail = null;
      _currentUserName = null;
      _currentAuthProvider = null;
      _repository.activeUserId = '';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', false);
      await prefs.remove('current_user_email');
      await prefs.remove('current_user_name');
      await prefs.remove('current_auth_provider');

      _safeNotify();
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    _safeNotify();
    try {
      final prefs = await SharedPreferences.getInstance();
      String themeStr = 'system';
      if (mode == ThemeMode.light) themeStr = 'light';
      if (mode == ThemeMode.dark) themeStr = 'dark';
      await prefs.setString('theme_mode$_userKeySuffix', themeStr);
      await prefs.setString('theme_mode', themeStr);
    } catch (e) {
      debugPrint('Error saving theme settings: $e');
    }
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    _safeNotify();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled$_userKeySuffix', enabled);
      await prefs.setBool('notifications_enabled', enabled);
      await _repository.refreshReminders(requestPermissions: enabled);
      if (_repository.notifications.isSupported) {
        _exactAlarmsAllowed = await _repository.notifications
            .canScheduleExactAlarms();
      }
    } catch (e) {
      debugPrint('Error saving notification settings: $e');
    }
    _safeNotify();
  }

  Future<void> setReminderSound(String sound) async {
    _reminderSound = sound;
    _safeNotify();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('reminder_sound$_userKeySuffix', sound);
      await prefs.setString('reminder_sound', sound);
      await _repository.refreshReminders();
    } catch (e) {
      debugPrint('Error saving sound settings: $e');
    }
    _safeNotify();
  }

  Future<void> loadIntakesForDate(DateTime date) async {
    _selectedDate = date;
    await _generateIntakesForDate(date);
    _todayIntakes = await _repository.getIntakesForDate(date);
    _safeNotify();
  }

  Future<void> addMedicine(Medicine medicine) async {
    await _repository.addMedicine(
      medicine.copyWith(userId: _repository.activeUserId),
    );
    await loadData();
  }

  Future<void> updateMedicine(Medicine medicine) async {
    await _repository.updateMedicine(
      medicine.copyWith(userId: _repository.activeUserId),
    );
    await loadData();
  }

  Future<void> deleteMedicine(String id) async {
    try {
      final med = _medicines.firstWhere((m) => m.id == id);
      if (med.imagePath != null && med.imagePath!.isNotEmpty) {
        await _repository.deleteImage(med.imagePath);
      }
    } catch (e) {
      debugPrint('Error deleting medicine photo: $e');
    }
    await _repository.deleteMedicine(id);
    await loadData();
  }

  Future<void> toggleMedicineActive(Medicine medicine) async {
    await _repository.toggleMedicineActive(medicine);
    await loadData();
  }

  Future<void> recordIntakeStatus(MedicineIntake intake, String status) async {
    final updated = intake.copyWith(
      status: status,
      actualTime: (status == 'taken' || status == 'skipped')
          ? DateTime.now()
          : null,
    );
    await _repository.updateIntake(updated);

    final doseKey = '${intake.medicineId}|${intake.scheduledTime}';
    final fireKey =
        '${_repository.activeUserId}_${intake.medicineId}_${intake.date}_${intake.scheduledTime}';

    if (status == 'taken' || status == 'skipped') {
      // Stop any ringing alarm sound, clear active alarm screen state,
      // cancel the active notification + snooze, and prevent re-ringing today.
      _snoozedAlarms.remove(doseKey);
      _firedAlarmKeys.add(fireKey);
      if (_activeAlarm != null &&
          _activeAlarm!.medicineId == intake.medicineId &&
          _activeAlarm!.scheduledTime == intake.scheduledTime) {
        _activeAlarm = null;
      }
      await _repository.notifications.cancelDoseAlarm(
        intake.medicineId,
        intake.scheduledTime,
      );
      await _repository.refreshReminders();
    } else if (status == 'pending') {
      _firedAlarmKeys.remove(fireKey);
      await _repository.refreshReminders();
    }

    _todayIntakes = await _repository.getIntakesForDate(_selectedDate);
    _historyIntakes = await _repository.getAllIntakes();
    _safeNotify();
  }

  Future<void> clearAllData() async {
    await _repository.clearAllData();
    await loadData();
  }

  Future<void> clearHistory() async {
    await _repository.clearHistory();
    await loadData();
  }

  // --- INTAKE LOG GENERATION LOGIC ---

  Future<void> _generateIntakesForDate(DateTime date) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final existingIntakes = await _repository.storage.getIntakes(
      dateStr,
      userId: _repository.activeUserId,
    );
    final allMeds = await _repository.getMedicines();

    final now = DateTime.now();
    final isDateToday = DateFormat('yyyy-MM-dd').format(now) == dateStr;

    final dateOnly = DateTime(date.year, date.month, date.day);
    final todayOnly = DateTime(now.year, now.month, now.day);
    final userPrefix = _repository.activeUserId.isNotEmpty
        ? '${_repository.activeUserId.hashCode.abs()}_'
        : '';

    for (final med in allMeds) {
      if (!med.isActive) continue;

      final startOnly = DateTime(
        med.startDate.year,
        med.startDate.month,
        med.startDate.day,
      );
      final endOnly = DateTime(
        med.endDate.year,
        med.endDate.month,
        med.endDate.day,
      );

      if (dateOnly.isBefore(startOnly) || dateOnly.isAfter(endOnly)) {
        continue;
      }

      for (final timeStr in med.reminderTimes.toSet()) {
        MedicineIntake? existing;
        for (final i in existingIntakes) {
          if (i.medicineId == med.id &&
              i.scheduledTime == timeStr &&
              i.date == dateStr) {
            existing = i;
            break;
          }
        }

        if (existing == null) {
          String initialStatus = 'pending';

          if (dateOnly.isBefore(todayOnly)) {
            initialStatus = 'missed';
          } else if (isDateToday) {
            final parts = timeStr.split(':');
            if (parts.length == 2) {
              final hour = int.tryParse(parts[0]) ?? 0;
              final minute = int.tryParse(parts[1]) ?? 0;
              final scheduledDateTime = DateTime(
                now.year,
                now.month,
                now.day,
                hour,
                minute,
              );

              if (now.isAfter(scheduledDateTime)) {
                initialStatus = 'missed';
              }
            }
          }

          final newIntake = MedicineIntake(
            id: '$userPrefix${med.id}_${dateStr}_${timeStr.replaceAll(':', '')}',
            userId: _repository.activeUserId,
            medicineId: med.id,
            medicineName: med.name,
            dosage: med.dosage,
            scheduledTime: timeStr,
            actualTime: null,
            status: initialStatus,
            date: dateStr,
          );

          await _repository.addIntake(newIntake);
        } else if (existing.status == 'pending' &&
            (existing.medicineName != med.name ||
                existing.dosage != med.dosage)) {
          await _repository.updateIntake(
            existing.copyWith(medicineName: med.name, dosage: med.dosage),
          );
        }
      }
    }
  }
}
