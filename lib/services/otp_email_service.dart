import 'package:flutter/foundation.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OtpDeliveryException implements Exception {
  final String message;
  final bool needsConfig;

  const OtpDeliveryException(this.message, {this.needsConfig = false});

  @override
  String toString() => message;
}

class EmailOtpConfig {
  final String senderEmail;
  final String appPassword;

  const EmailOtpConfig({
    required this.senderEmail,
    required this.appPassword,
  });

  bool get isConfigured =>
      senderEmail.trim().isNotEmpty && appPassword.trim().isNotEmpty;
}

/// Sends real 6-digit OTP verification emails via Gmail SMTP using a
/// sender Gmail address and 16-character Google App Password.
///
/// Credentials can be supplied either via:
/// - `--dart-define=OTP_GMAIL_USER=... --dart-define=OTP_GMAIL_APP_PASSWORD=...`
/// - In-app Settings / OTP Setup dialog (saved locally on the device).
///
/// Note for Play Store production release: move SMTP sending to your server
/// (`backend/api/auth/email_send_otp.php`) so SMTP credentials never ship
/// inside the APK.
class OtpEmailService {
  OtpEmailService._();

  static const _prefSenderKey = 'otp_gmail_sender';
  static const _prefPasswordKey = 'otp_gmail_app_password';

  static const _envSender = String.fromEnvironment('OTP_GMAIL_USER');
  static const _envPassword = String.fromEnvironment('OTP_GMAIL_APP_PASSWORD');

  static Future<EmailOtpConfig> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSender = prefs.getString(_prefSenderKey)?.trim() ?? '';
    final savedPass = prefs.getString(_prefPasswordKey)?.trim() ?? '';

    final sender = savedSender.isNotEmpty ? savedSender : _envSender.trim();
    final pass = savedPass.isNotEmpty ? savedPass : _envPassword.trim();
    return EmailOtpConfig(senderEmail: sender, appPassword: pass);
  }

  static Future<void> saveConfig({
    required String senderEmail,
    required String appPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefSenderKey, senderEmail.trim());
    // Google displays App Passwords grouped with spaces; strip whitespace.
    await prefs.setString(
      _prefPasswordKey,
      appPassword.replaceAll(RegExp(r'\s+'), ''),
    );
  }

  static Future<void> clearConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefSenderKey);
    await prefs.remove(_prefPasswordKey);
  }

  /// Sends a real 6-digit OTP email to [recipientEmail].
  static Future<void> sendOtpEmail({
    required String recipientEmail,
    required String otpCode,
    required String providerLabel,
  }) async {
    final recipient = recipientEmail.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(recipient)) {
      throw const OtpDeliveryException(
        'Please provide a valid recipient email address.',
      );
    }

    final config = await loadConfig();
    if (!config.isConfigured) {
      throw const OtpDeliveryException(
        'Gmail SMTP sender is not configured yet. Tap "Setup Sender Gmail" to enter your sender Gmail and 16-character App Password.',
        needsConfig: true,
      );
    }

    final smtpServer = gmail(config.senderEmail, config.appPassword);

    final message = Message()
      ..from = Address(config.senderEmail, 'Medicine Reminder')
      ..recipients.add(recipient)
      ..subject = 'Your Medicine Reminder Verification Code'
      ..text =
          'Your 6-digit verification code for $providerLabel sign-in is: $otpCode\n\n'
              'This code expires in 5 minutes.\n'
              'If you did not request this code, you can safely ignore this email.'
      ..html = '''
<div style="font-family: Arial, sans-serif; max-width: 480px; margin: 0 auto; padding: 24px; border: 1px solid #E9DFD2; border-radius: 14px; background: #FFFDFC;">
  <h2 style="color: #B85C38; margin-top: 0;">Medicine Reminder</h2>
  <p style="color: #292521; font-size: 15px;">Use the verification code below to complete your <strong>$providerLabel</strong> sign-in:</p>
  <div style="margin: 24px 0; padding: 16px; text-align: center; background: #F6F1E8; border-radius: 12px; font-size: 32px; font-weight: bold; letter-spacing: 8px; color: #292521;">
    $otpCode
  </div>
  <p style="color: #756E66; font-size: 13px;">This code expires in <strong>5 minutes</strong>. Do not share this code with anyone.</p>
  <p style="color: #756E66; font-size: 12px; margin-bottom: 0;">If you did not request this sign-in, you can safely ignore this email.</p>
</div>
''';

    try {
      await send(message, smtpServer).timeout(const Duration(seconds: 20));
    } on MailerException catch (e) {
      debugPrint('SMTP MailerException: ${e.message}');
      final raw = e.toString().toLowerCase();
      if (raw.contains('535') || raw.contains('badcredentials') || raw.contains('auth')) {
        throw const OtpDeliveryException(
          'Gmail rejected the sender email or App Password. Verify 2-Step Verification is ON and use a valid 16-character App Password.',
          needsConfig: true,
        );
      }
      throw const OtpDeliveryException(
        'Could not send OTP email. Check your internet connection and sender Gmail settings.',
      );
    } catch (e) {
      debugPrint('SMTP send error: $e');
      throw const OtpDeliveryException(
        'Failed to deliver OTP email. Please check your internet connection and try again.',
      );
    }
  }
}
