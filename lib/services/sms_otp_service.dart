import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum SmsProviderType {
  firebase,
  fast2sms,
  msg91,
  twilio,
  customPhp,
}

extension SmsProviderTypeLabel on SmsProviderType {
  String get label => switch (this) {
        SmsProviderType.firebase => 'Firebase Phone Auth (Default)',
        SmsProviderType.fast2sms => 'Fast2SMS (India)',
        SmsProviderType.msg91 => 'MSG91 (India)',
        SmsProviderType.twilio => 'Twilio (Global)',
        SmsProviderType.customPhp => 'Custom PHP Backend',
      };

  String get key => name;
}

class SmsDeliveryException implements Exception {
  final String message;
  final bool needsConfig;

  const SmsDeliveryException(this.message, {this.needsConfig = false});

  @override
  String toString() => message;
}

class SmsOtpConfig {
  final SmsProviderType provider;
  final String apiKey; // Fast2SMS api key / MSG91 authkey / Twilio Auth Token
  final String senderOrSid; // Twilio Account SID
  final String fromOrTemplate; // Twilio From Number / MSG91 Template ID
  final String phpBaseUrl; // e.g. https://yourserver.com/api

  const SmsOtpConfig({
    this.provider = SmsProviderType.firebase,
    this.apiKey = '',
    this.senderOrSid = '',
    this.fromOrTemplate = '',
    this.phpBaseUrl = '',
  });

  bool get isConfigured => switch (provider) {
        SmsProviderType.firebase => true,
        SmsProviderType.fast2sms => apiKey.trim().isNotEmpty,
        SmsProviderType.msg91 =>
          apiKey.trim().isNotEmpty && fromOrTemplate.trim().isNotEmpty,
        SmsProviderType.twilio =>
          senderOrSid.trim().isNotEmpty &&
              apiKey.trim().isNotEmpty &&
              fromOrTemplate.trim().isNotEmpty,
        SmsProviderType.customPhp => phpBaseUrl.trim().isNotEmpty,
      };
}

/// Sends real SMS OTP codes using Fast2SMS, MSG91, Twilio, or a Custom PHP
/// backend (`/api/auth/mobile_send_otp.php`).
///
/// Credentials can be configured via `--dart-define` or the in-app SMS Gateway
/// Setup dialog. For Play Store production builds, prefer **Custom PHP Backend**
/// so provider API keys stay on your server instead of inside the APK.
class SmsOtpService {
  SmsOtpService._();

  static const _prefProvider = 'sms_otp_provider';
  static const _prefApiKey = 'sms_otp_api_key';
  static const _prefSenderOrSid = 'sms_otp_sender_or_sid';
  static const _prefFromOrTemplate = 'sms_otp_from_or_template';
  static const _prefPhpUrl = 'sms_otp_php_url';

  static const _envProvider = String.fromEnvironment('SMS_PROVIDER');
  static const _envApiKey = String.fromEnvironment('SMS_API_KEY');
  static const _envSenderOrSid = String.fromEnvironment('SMS_SENDER_OR_SID');
  static const _envFromOrTemplate =
      String.fromEnvironment('SMS_FROM_OR_TEMPLATE');
  static const _envPhpUrl = String.fromEnvironment('SMS_PHP_BASE_URL');

  static SmsProviderType _parseProvider(String? value) {
    for (final p in SmsProviderType.values) {
      if (p.key.toLowerCase() == (value ?? '').trim().toLowerCase()) {
        return p;
      }
    }
    return SmsProviderType.firebase;
  }

  static Future<SmsOtpConfig> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final savedProvider = prefs.getString(_prefProvider);
    final provider = _parseProvider(
      (savedProvider != null && savedProvider.isNotEmpty)
          ? savedProvider
          : _envProvider,
    );

    String read(String prefKey, String envVal) {
      final saved = prefs.getString(prefKey)?.trim() ?? '';
      return saved.isNotEmpty ? saved : envVal.trim();
    }

    return SmsOtpConfig(
      provider: provider,
      apiKey: read(_prefApiKey, _envApiKey),
      senderOrSid: read(_prefSenderOrSid, _envSenderOrSid),
      fromOrTemplate: read(_prefFromOrTemplate, _envFromOrTemplate),
      phpBaseUrl: read(_prefPhpUrl, _envPhpUrl),
    );
  }

  static Future<void> saveConfig(SmsOtpConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefProvider, config.provider.key);
    await prefs.setString(_prefApiKey, config.apiKey.trim());
    await prefs.setString(_prefSenderOrSid, config.senderOrSid.trim());
    await prefs.setString(_prefFromOrTemplate, config.fromOrTemplate.trim());
    await prefs.setString(_prefPhpUrl, config.phpBaseUrl.trim());
  }

  /// Sends an OTP SMS. Returns `true` if the server manages OTP verification
  /// (`customPhp` backend), or `false` if the app verifies the generated OTP.
  static Future<bool> sendOtpSms({
    required String countryCode,
    required String phoneNumber,
    required String otpCode,
    http.Client? client,
  }) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final cleanCode = countryCode.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.length < 10) {
      throw const SmsDeliveryException(
        'Please enter a valid 10-digit mobile number.',
      );
    }

    final config = await loadConfig();
    if (!config.isConfigured) {
      throw const SmsDeliveryException(
        'SMS gateway is not configured yet. Tap "Setup SMS Gateway" to enter your Fast2SMS, MSG91, Twilio, or PHP API credentials.',
        needsConfig: true,
      );
    }

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;

    try {
      switch (config.provider) {
        case SmsProviderType.firebase:
          throw const SmsDeliveryException(
            'Use FirebasePhoneAuthService for Firebase Phone Auth.',
          );
        case SmsProviderType.fast2sms:
          await _sendFast2Sms(httpClient, config, cleanPhone, otpCode);
          return false;
        case SmsProviderType.msg91:
          await _sendMsg91(httpClient, config, cleanCode, cleanPhone, otpCode);
          return false;
        case SmsProviderType.twilio:
          await _sendTwilio(httpClient, config, cleanCode, cleanPhone, otpCode);
          return false;
        case SmsProviderType.customPhp:
          await _sendCustomPhp(httpClient, config, cleanPhone);
          return true;
      }
    } on SmsDeliveryException {
      rethrow;
    } catch (e) {
      debugPrint('SMS send error: $e');
      throw const SmsDeliveryException(
        'Could not send SMS OTP. Check your internet connection and SMS gateway credentials.',
      );
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// Verifies an OTP against the custom PHP backend when `customPhp` is selected.
  static Future<void> verifyOtpWithPhpBackend({
    required String phoneNumber,
    required String otpCode,
    http.Client? client,
  }) async {
    final config = await loadConfig();
    if (config.provider != SmsProviderType.customPhp || !config.isConfigured) {
      throw const SmsDeliveryException(
        'Custom PHP backend URL is not configured.',
        needsConfig: true,
      );
    }

    final base = config.phpBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final url = Uri.parse('$base/auth/mobile_verify_otp.php');
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;

    try {
      final response = await httpClient
          .post(
            url,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'mobile_number': cleanPhone,
              'otp': otpCode.trim(),
            }),
          )
          .timeout(const Duration(seconds: 20));

      final body = _safeJsonDecode(response.body);
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          body['success'] != true) {
        throw SmsDeliveryException(
          (body['error'] as String?) ?? 'Invalid or expired OTP.',
        );
      }
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  static Future<void> _sendFast2Sms(
    http.Client client,
    SmsOtpConfig config,
    String phone10,
    String otpCode,
  ) async {
    final uri = Uri.parse('https://www.fast2sms.com/dev/bulkV2');
    // Uses Quick SMS (`route: 'q'`) so Fast2SMS delivers OTPs immediately
    // without requiring website verification or TRAI DLT registration.
    final response = await client
        .post(
          uri,
          headers: {
            'authorization': config.apiKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'route': 'q',
            'message':
                'Your Medicine Reminder verification code is $otpCode. Valid for 5 minutes.',
            'language': 'english',
            'flash': 0,
            'numbers': phone10,
          }),
        )
        .timeout(const Duration(seconds: 20));

    final body = _safeJsonDecode(response.body);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['return'] == false) {
      final msg = body['message'] is List
          ? (body['message'] as List).join(' ')
          : (body['message'] as String?);
      throw SmsDeliveryException(
        msg ?? 'Fast2SMS rejected the request. Check your API key & wallet balance.',
        needsConfig: response.statusCode == 401 || response.statusCode == 403,
      );
    }
  }

  static Future<void> _sendMsg91(
    http.Client client,
    SmsOtpConfig config,
    String countryCode,
    String phone10,
    String otpCode,
  ) async {
    final uri = Uri.parse('https://control.msg91.com/api/v5/otp').replace(
      queryParameters: {
        'template_id': config.fromOrTemplate,
        'mobile': '$countryCode$phone10',
        'otp': otpCode,
        'otp_expiry': '5',
      },
    );
    final response = await client
        .post(
          uri,
          headers: {
            'authkey': config.apiKey,
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 20));

    final body = _safeJsonDecode(response.body);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['type'] == 'error') {
      throw SmsDeliveryException(
        (body['message'] as String?) ??
            'MSG91 rejected the request. Check your AuthKey and Template ID.',
        needsConfig: response.statusCode == 401 || response.statusCode == 403,
      );
    }
  }

  static Future<void> _sendTwilio(
    http.Client client,
    SmsOtpConfig config,
    String countryCode,
    String phone10,
    String otpCode,
  ) async {
    final uri = Uri.parse(
      'https://api.twilio.com/2010-04-01/Accounts/${config.senderOrSid}/Messages.json',
    );
    final basicAuth = base64Encode(
      utf8.encode('${config.senderOrSid}:${config.apiKey}'),
    );
    final response = await client
        .post(
          uri,
          headers: {
            'Authorization': 'Basic $basicAuth',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'To': '+$countryCode$phone10',
            'From': config.fromOrTemplate,
            'Body':
                'Your Medicine Reminder verification code is $otpCode. Valid for 5 minutes.',
          },
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = _safeJsonDecode(response.body);
      throw SmsDeliveryException(
        (body['message'] as String?) ??
            'Twilio rejected the request. Check your SID, Auth Token, and From number.',
        needsConfig: response.statusCode == 401 || response.statusCode == 403,
      );
    }
  }

  static Future<void> _sendCustomPhp(
    http.Client client,
    SmsOtpConfig config,
    String phone10,
  ) async {
    final base = config.phpBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/auth/mobile_send_otp.php');
    final response = await client
        .post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'mobile_number': phone10}),
        )
        .timeout(const Duration(seconds: 20));

    final body = _safeJsonDecode(response.body);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] != true) {
      throw SmsDeliveryException(
        (body['error'] as String?) ??
            'PHP SMS endpoint failed to dispatch OTP.',
        needsConfig: response.statusCode == 503 || response.statusCode == 404,
      );
    }
  }

  static Map<String, dynamic> _safeJsonDecode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }
}
