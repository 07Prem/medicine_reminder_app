import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:medicine_reminder_app/services/sms_otp_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('throws needsConfig error when Fast2SMS has no API key configured', () async {
    await SmsOtpService.saveConfig(
      const SmsOtpConfig(provider: SmsProviderType.fast2sms),
    );
    expect(
      () => SmsOtpService.sendOtpSms(
        countryCode: '+91',
        phoneNumber: '9876543210',
        otpCode: '123456',
      ),
      throwsA(
        isA<SmsDeliveryException>().having((e) => e.needsConfig, 'needsConfig', isTrue),
      ),
    );
  });

  test('sends OTP request via Fast2SMS API with authorization header', () async {
    await SmsOtpService.saveConfig(
      const SmsOtpConfig(
        provider: SmsProviderType.fast2sms,
        apiKey: 'fast2sms-test-key',
      ),
    );

    Uri? requestedUri;
    Map<String, String>? requestedHeaders;
    Map<String, dynamic>? requestedBody;

    final mockClient = MockClient((request) async {
      requestedUri = request.url;
      requestedHeaders = request.headers;
      requestedBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({'return': true}), 200);
    });

    final serverVerifies = await SmsOtpService.sendOtpSms(
      countryCode: '+91',
      phoneNumber: '9876543210',
      otpCode: '654321',
      client: mockClient,
    );

    expect(serverVerifies, isFalse);
    expect(requestedUri.toString(), contains('fast2sms.com/dev/bulkV2'));
    expect(requestedHeaders!['authorization'], 'fast2sms-test-key');
    expect(requestedBody!['route'], 'q');
    expect(requestedBody!['numbers'], '9876543210');
    expect(requestedBody!['message'], contains('654321'));
  });

  test('sends OTP request via Custom PHP backend and returns serverVerifies=true', () async {
    await SmsOtpService.saveConfig(
      const SmsOtpConfig(
        provider: SmsProviderType.customPhp,
        phpBaseUrl: 'https://example.com/api/',
      ),
    );

    final mockClient = MockClient((request) async {
      expect(
        request.url.toString(),
        'https://example.com/api/auth/mobile_send_otp.php',
      );
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['mobile_number'], '9876543210');
      return http.Response(jsonEncode({'success': true}), 200);
    });

    final serverVerifies = await SmsOtpService.sendOtpSms(
      countryCode: '+91',
      phoneNumber: '9876543210',
      otpCode: '112233',
      client: mockClient,
    );

    expect(serverVerifies, isTrue);
  });

  test('sends OTP request via Twilio with Basic Auth', () async {
    await SmsOtpService.saveConfig(
      const SmsOtpConfig(
        provider: SmsProviderType.twilio,
        senderOrSid: 'AC123',
        apiKey: 'secret-token',
        fromOrTemplate: '+15551234567',
      ),
    );

    final mockClient = MockClient((request) async {
      expect(
        request.url.toString(),
        contains('api.twilio.com/2010-04-01/Accounts/AC123/Messages.json'),
      );
      expect(request.headers['Authorization'], startsWith('Basic '));
      expect(request.body, contains('9876543210'));
      return http.Response(jsonEncode({'sid': 'SM123'}), 201);
    });

    final serverVerifies = await SmsOtpService.sendOtpSms(
      countryCode: '+91',
      phoneNumber: '9876543210',
      otpCode: '778899',
      client: mockClient,
    );

    expect(serverVerifies, isFalse);
  });
}
