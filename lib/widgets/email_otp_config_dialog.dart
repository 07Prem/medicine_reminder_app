import 'package:flutter/material.dart';
import '../services/otp_email_service.dart';

/// Dialog for configuring the sender Gmail address and 16-character Google
/// App Password used to send real OTP verification emails via Gmail SMTP.
class EmailOtpConfigDialog extends StatefulWidget {
  const EmailOtpConfigDialog({super.key});

  @override
  State<EmailOtpConfigDialog> createState() => _EmailOtpConfigDialogState();
}

class _EmailOtpConfigDialogState extends State<EmailOtpConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final config = await OtpEmailService.loadConfig();
    if (!mounted) return;
    _emailController.text = config.senderEmail;
    _passwordController.text = config.appPassword;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await OtpEmailService.saveConfig(
      senderEmail: _emailController.text.trim(),
      appPassword: _passwordController.text.trim(),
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
          Icon(
            Icons.mark_email_read_outlined,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          const Expanded(child: Text('Gmail SMTP OTP Setup')),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'To send real 6-digit OTPs to any email inbox:\n'
                        '1. Open your Google Account → Security\n'
                        '2. Turn ON 2-Step Verification\n'
                        '3. Search "App passwords" & create one\n'
                        '4. Paste your sender Gmail and 16-char App Password below.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Sender Gmail Address',
                        hintText: 'yourapp@gmail.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        final v = value?.trim() ?? '';
                        if (v.isEmpty ||
                            !RegExp(
                              r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                            ).hasMatch(v)) {
                          return 'Enter a valid Gmail address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: '16-Char App Password',
                        hintText: 'abcd efgh ijkl mnop',
                        prefixIcon: const Icon(Icons.key_outlined),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(
                              () => _obscurePassword = !_obscurePassword,
                            );
                          },
                        ),
                      ),
                      validator: (value) {
                        final cleaned = (value ?? '').replaceAll(
                          RegExp(r'\s+'),
                          '',
                        );
                        if (cleaned.length < 16) {
                          return 'Enter your 16-character Google App Password';
                        }
                        return null;
                      },
                    ),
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
