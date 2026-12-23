import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/medicine_provider.dart';
import '../../services/firebase_phone_auth_service.dart';
import '../../services/sms_otp_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/sms_gateway_config_dialog.dart';
import '../main_shell.dart';

class MobileLoginScreen extends StatefulWidget {
  const MobileLoginScreen({super.key});

  @override
  State<MobileLoginScreen> createState() => _MobileLoginScreenState();
}

class _MobileLoginScreenState extends State<MobileLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  final String _countryCode = '+91';
  bool _otpSent = false;
  bool _useFirebase = true;
  bool _serverVerifiesOtp = false;
  bool _isLoading = false;
  bool _needsGatewayConfig = false;
  int _countdownSeconds = 30;
  String? _firebaseVerificationId;
  int? _firebaseResendToken;
  String? _errorMessage;
  Timer? _timer;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _countdownSeconds = 30;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdownSeconds <= 0) {
        timer.cancel();
      } else {
        setState(() {
          _countdownSeconds--;
        });
      }
    });
  }

  Future<void> _completeMobileLogin(String phoneIdentifier) async {
    final provider = Provider.of<MedicineProvider>(context, listen: false);
    final digits = phoneIdentifier.replaceAll(RegExp(r'\D'), '');
    final suffix = digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
    final success = await provider.loginWithSocialProvider(
      provider: 'Mobile',
      email: phoneIdentifier.startsWith('+') ? phoneIdentifier : '$_countryCode$digits',
      name: 'User $suffix',
    );
    if (success && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const MainShell()),
        (route) => false,
      );
    }
  }

  Future<void> _openGatewaySetup({bool retrySend = false}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => const SmsGatewayConfigDialog(),
    );
    if (saved == true && mounted) {
      setState(() {
        _needsGatewayConfig = false;
        _errorMessage = null;
      });
      if (retrySend && _phoneController.text.trim().length == 10) {
        await _sendOtp(isResend: true);
      }
    }
  }

  Future<void> _sendOtp({bool isResend = false}) async {
    if (!isResend && !_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _needsGatewayConfig = false;
    });

    final phone = _phoneController.text.trim();
    final e164 = '$_countryCode$phone';
    final config = await SmsOtpService.loadConfig();

    // Default: Firebase Phone Auth (real SMS OTP via project e-com-e41a4)
    if (config.provider == SmsProviderType.firebase) {
      _useFirebase = true;
      await FirebasePhoneAuthService.sendOtp(
        phoneE164: e164,
        forceResendingToken: isResend ? _firebaseResendToken : null,
        onCodeSent: (verificationId, resendToken) {
          if (!mounted) return;
          setState(() {
            _isLoading = false;
            _otpSent = true;
            _firebaseVerificationId = verificationId;
            _firebaseResendToken = resendToken;
            _otpController.clear();
          });
          _startTimer();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('OTP sent via SMS to $e164.')),
          );
        },
        onAutoVerified: (verifiedPhone) async {
          if (!mounted) return;
          await _completeMobileLogin(verifiedPhone);
        },
        onFailed: (errorMsg) {
          if (!mounted) return;
          setState(() {
            _isLoading = false;
            _errorMessage = errorMsg;
          });
        },
      );
      return;
    }

    // Alternate configured gateway (Fast2SMS / MSG91 / Twilio / Custom PHP)
    _useFirebase = false;
    if (!mounted) return;
    final provider = Provider.of<MedicineProvider>(context, listen: false);
    final code = provider.sendLocalOtp(phone);

    try {
      final serverVerifies = await SmsOtpService.sendOtpSms(
        countryCode: _countryCode,
        phoneNumber: phone,
        otpCode: code,
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _otpSent = true;
        _serverVerifiesOtp = serverVerifies;
        _otpController.clear();
      });
      _startTimer();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('OTP sent via SMS to $e164.'),
        ),
      );
    } on SmsDeliveryException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _needsGatewayConfig = e.needsConfig;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not send SMS OTP. Please try again.';
      });
    }
  }

  Future<void> _verifyOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final phone = _phoneController.text.trim();
      final otp = _otpController.text.trim();

      if (_useFirebase) {
        if (_firebaseVerificationId == null) {
          throw Exception('Please request a new OTP first.');
        }
        final verifiedPhone = await FirebasePhoneAuthService.verifyOtp(
          verificationId: _firebaseVerificationId!,
          smsCode: otp,
        );
        if (!mounted) return;
        await _completeMobileLogin(
          verifiedPhone.isNotEmpty ? verifiedPhone : '$_countryCode$phone',
        );
        return;
      }

      final provider = Provider.of<MedicineProvider>(context, listen: false);
      bool success = false;
      if (_serverVerifiesOtp) {
        await SmsOtpService.verifyOtpWithPhpBackend(
          phoneNumber: phone,
          otpCode: otp,
        );
        await _completeMobileLogin('$_countryCode$phone');
        return;
      } else {
        success = await provider.verifyLocalOtpAndLogin(
          phoneNumber: phone,
          otp: otp,
        );
      }

      if (success && mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const MainShell()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Login with Mobile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'SMS OTP Provider Settings',
            onPressed: () => _openGatewaySetup(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.phone_android_outlined,
                    size: 80,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _otpSent ? 'Enter OTP Verification' : 'Login with Mobile',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _otpSent
                        ? 'Enter the 6-digit SMS OTP sent to $_countryCode ${_phoneController.text}'
                        : 'Enter your mobile number to receive a real 6-digit SMS OTP via Firebase.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: theme.colorScheme.error.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (_needsGatewayConfig) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _openGatewaySetup(retrySend: true),
                              icon: const Icon(Icons.settings_outlined, size: 18),
                              label: const Text('Setup SMS Gateway'),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (!_otpSent) ...[
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      style: TextStyle(color: theme.colorScheme.onSurface),
                      decoration: InputDecoration(
                        labelText: 'Mobile Number',
                        prefixText: '$_countryCode | ',
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your mobile number';
                        }
                        if (!RegExp(r'^\d{10}$').hasMatch(value.trim())) {
                          return 'Please enter a valid 10-digit mobile number';
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => _sendOtp(),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: _isLoading ? 'Sending...' : 'Send OTP',
                      icon: Icons.sms_outlined,
                      onPressed: _isLoading ? null : () => _sendOtp(),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.sms_outlined,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Check your SMS messages for the 6-digit code. Android may auto-fill it automatically.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 10,
                      ),
                      decoration: const InputDecoration(
                        labelText: '6-Digit SMS OTP',
                        prefixIcon: Icon(Icons.lock_clock_outlined),
                        counterText: '',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter the OTP';
                        }
                        if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
                          return 'OTP must be 6 digits';
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => _verifyOtp(),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: _isLoading ? 'Verifying...' : 'Verify OTP',
                      icon: Icons.check_circle_outline,
                      onPressed: _isLoading ? null : _verifyOtp,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: (_isLoading || _countdownSeconds > 0)
                              ? null
                              : () => _sendOtp(isResend: true),
                          child: Text(
                            _countdownSeconds > 0
                                ? 'Resend OTP in 00:${_countdownSeconds.toString().padLeft(2, '0')}'
                                : 'Resend OTP',
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _otpSent = false;
                              _serverVerifiesOtp = false;
                              _firebaseVerificationId = null;
                              _errorMessage = null;
                              _otpController.clear();
                              _timer?.cancel();
                            });
                          },
                          child: const Text('Change Number'),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back to Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
