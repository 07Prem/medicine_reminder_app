import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/medicine_provider.dart';
import '../../services/otp_email_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/email_otp_config_dialog.dart';

typedef OtpEmailSender = Future<void> Function({
  required String recipientEmail,
  required String otpCode,
  required String providerLabel,
});

/// Reusable 6-digit OTP verification step used across all email and social
/// sign-in / registration flows.
///
/// Sends the real OTP code to the user's email inbox via Gmail SMTP
/// (`OtpEmailService`) and NEVER displays the OTP code on screen.
class OtpVerificationScreen extends StatefulWidget {
  final String identifier;
  final String destinationLabel;
  final String providerLabel;
  final OtpEmailSender? emailSenderOverride;

  const OtpVerificationScreen({
    super.key,
    required this.identifier,
    required this.destinationLabel,
    required this.providerLabel,
    @visibleForTesting this.emailSenderOverride,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();

  String? _errorMessage;
  bool _needsGmailConfig = false;
  bool _isSending = false;
  bool _otpSent = false;
  bool _isVerifying = false;
  int _countdownSeconds = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sendOtp(initial: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startCountdown() {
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

  Future<void> _sendOtp({bool initial = false}) async {
    setState(() {
      _isSending = true;
      _errorMessage = null;
      _needsGmailConfig = false;
    });

    final provider = Provider.of<MedicineProvider>(context, listen: false);
    final code = provider.sendLocalOtpForIdentifier(widget.identifier);

    try {
      final sender = widget.emailSenderOverride ?? OtpEmailService.sendOtpEmail;
      await sender(
        recipientEmail: widget.destinationLabel,
        otpCode: code,
        providerLabel: widget.providerLabel,
      );
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _otpSent = true;
        _otpController.clear();
      });
      _startCountdown();

      if (!initial) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'A new verification code was sent to ${widget.destinationLabel}.',
            ),
          ),
        );
      }
    } on OtpDeliveryException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _otpSent = false;
        _needsGmailConfig = e.needsConfig;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _otpSent = false;
        _errorMessage = 'Could not send OTP email. Please try again.';
      });
    }
  }

  Future<void> _openGmailConfig() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => const EmailOtpConfigDialog(),
    );
    if (saved == true && mounted) {
      await _sendOtp();
    }
  }

  Future<void> _verify() async {
    if (!_otpSent) {
      await _sendOtp();
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final provider = Provider.of<MedicineProvider>(context, listen: false);
      final ok = provider.verifyLocalOtpForIdentifier(
        identifier: widget.identifier,
        otp: _otpController.text.trim(),
      );
      if (ok && mounted) {
        Navigator.pop(context, true);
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
          _isVerifying = false;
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
        title: const Text('OTP Verification'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Gmail SMTP OTP Setup',
            onPressed: _openGmailConfig,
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
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mark_email_read_outlined,
                      size: 44,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Verify ${widget.providerLabel} Sign-In',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isSending
                        ? 'Sending a 6-digit verification code to\n${widget.destinationLabel}...'
                        : _otpSent
                            ? 'We sent a 6-digit verification code to\n${widget.destinationLabel}'
                            : 'Verification code will be emailed to\n${widget.destinationLabel}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_isSending) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ] else if (_otpSent && _errorMessage == null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.mail_outline,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Please check your email inbox (and Spam/Junk folder). The code expires in 5 minutes.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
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
                          if (_needsGmailConfig) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: _openGmailConfig,
                              icon: const Icon(Icons.settings_outlined, size: 18),
                              label: const Text('Setup Sender Gmail'),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _otpController,
                    enabled: !_isSending && _otpSent,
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
                      labelText: '6-Digit OTP from Email',
                      prefixIcon: Icon(Icons.lock_clock_outlined),
                      counterText: '',
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Please enter the 6-digit OTP from your email';
                      }
                      if (!RegExp(r'^\d{6}$').hasMatch(trimmed)) {
                        return 'OTP must be 6 digits';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => _verify(),
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: _isSending
                        ? 'Sending OTP...'
                        : (_otpSent
                            ? (_isVerifying
                                ? 'Verifying...'
                                : 'Verify & Continue')
                            : 'Send OTP to Email'),
                    icon: _otpSent
                        ? Icons.check_circle_outline
                        : Icons.send_outlined,
                    onPressed: (_isSending || _isVerifying) ? null : _verify,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: (_isSending ||
                                (_otpSent && _countdownSeconds > 0))
                            ? null
                            : () => _sendOtp(),
                        child: Text(
                          (_otpSent && _countdownSeconds > 0)
                              ? 'Resend OTP in 00:${_countdownSeconds.toString().padLeft(2, '0')}'
                              : 'Resend OTP',
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                    ],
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
