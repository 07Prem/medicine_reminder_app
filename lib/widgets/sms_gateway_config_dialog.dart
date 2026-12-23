import 'package:flutter/material.dart';
import '../services/sms_otp_service.dart';

/// Dialog for configuring a real SMS OTP provider (Fast2SMS, MSG91, Twilio,
/// or Custom PHP Backend) without hardcoding API secrets in the app.
class SmsGatewayConfigDialog extends StatefulWidget {
  const SmsGatewayConfigDialog({super.key});

  @override
  State<SmsGatewayConfigDialog> createState() => _SmsGatewayConfigDialogState();
}

class _SmsGatewayConfigDialogState extends State<SmsGatewayConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  final _apiKeyController = TextEditingController();
  final _senderOrSidController = TextEditingController();
  final _fromOrTemplateController = TextEditingController();
  final _phpUrlController = TextEditingController();

  SmsProviderType _provider = SmsProviderType.firebase;
  bool _obscureSecret = true;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final config = await SmsOtpService.loadConfig();
    if (!mounted) return;
    _provider = config.provider;
    _apiKeyController.text = config.apiKey;
    _senderOrSidController.text = config.senderOrSid;
    _fromOrTemplateController.text = config.fromOrTemplate;
    _phpUrlController.text = config.phpBaseUrl;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _senderOrSidController.dispose();
    _fromOrTemplateController.dispose();
    _phpUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await SmsOtpService.saveConfig(
      SmsOtpConfig(
        provider: _provider,
        apiKey: _apiKeyController.text.trim(),
        senderOrSid: _senderOrSidController.text.trim(),
        fromOrTemplate: _fromOrTemplateController.text.trim(),
        phpBaseUrl: _phpUrlController.text.trim(),
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.sms_outlined, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          const Expanded(child: Text('SMS OTP Gateway Setup')),
        ],
      ),
      content: _loading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator()),
            )
          : SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<SmsProviderType>(
                      key: ValueKey(_provider),
                      initialValue: _provider,
                      decoration: const InputDecoration(
                        labelText: 'SMS Provider',
                        prefixIcon: Icon(Icons.cloud_outlined),
                      ),
                      items: SmsProviderType.values
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type.label),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _provider = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    if (_provider == SmsProviderType.firebase) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Connected to Firebase project e-com-e41a4! No API key needed — just make sure Phone sign-in is enabled in Firebase Console → Authentication → Sign-in method → Phone.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ] else if (_provider == SmsProviderType.fast2sms) ...[
                      Text(
                        'Get your API key from fast2sms.com → Dev API.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _apiKeyController,
                        obscureText: _obscureSecret,
                        decoration: InputDecoration(
                          labelText: 'Fast2SMS API Key',
                          prefixIcon: const Icon(Icons.key_outlined),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureSecret
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () =>
                                setState(() => _obscureSecret = !_obscureSecret),
                          ),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Enter your Fast2SMS API key'
                                : null,
                      ),
                    ] else if (_provider == SmsProviderType.msg91) ...[
                      Text(
                        'Enter your MSG91 AuthKey and approved OTP Template ID.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _apiKeyController,
                        obscureText: _obscureSecret,
                        decoration: InputDecoration(
                          labelText: 'MSG91 AuthKey',
                          prefixIcon: const Icon(Icons.key_outlined),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureSecret
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () =>
                                setState(() => _obscureSecret = !_obscureSecret),
                          ),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Enter your MSG91 AuthKey'
                                : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _fromOrTemplateController,
                        decoration: const InputDecoration(
                          labelText: 'OTP Template ID',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Enter your MSG91 Template ID'
                                : null,
                      ),
                    ] else if (_provider == SmsProviderType.twilio) ...[
                      Text(
                        'Enter your Twilio Account SID, Auth Token, and From Number.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _senderOrSidController,
                        decoration: const InputDecoration(
                          labelText: 'Account SID',
                          hintText: 'ACxxxxxxxx...',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Enter your Twilio Account SID'
                                : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _apiKeyController,
                        obscureText: _obscureSecret,
                        decoration: InputDecoration(
                          labelText: 'Auth Token',
                          prefixIcon: const Icon(Icons.key_outlined),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureSecret
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () =>
                                setState(() => _obscureSecret = !_obscureSecret),
                          ),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Enter your Twilio Auth Token'
                                : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _fromOrTemplateController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Twilio From Number',
                          hintText: '+1XXXXXXXXXX',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Enter your Twilio From number'
                                : null,
                      ),
                    ] else ...[
                      Text(
                        'Recommended for Play Store: connects to your server\'s /auth/mobile_send_otp.php and /auth/mobile_verify_otp.php.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _phpUrlController,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'PHP API Base URL',
                          hintText: 'https://yourserver.com/api',
                          prefixIcon: Icon(Icons.link),
                        ),
                        validator: (v) {
                          final trimmed = v?.trim() ?? '';
                          if (trimmed.isEmpty ||
                              !(trimmed.startsWith('http://') ||
                                  trimmed.startsWith('https://'))) {
                            return 'Enter a valid http(s) API base URL';
                          }
                          return null;
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: (_loading || _saving) ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
