import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/medicine_provider.dart';
import '../main_shell.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import 'mobile_login_screen.dart';
import 'otp_verification_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoggingIn = false;
  String? _errorMessage;

  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoggingIn = true;
      _errorMessage = null;
    });

    try {
      final provider = Provider.of<MedicineProvider>(context, listen: false);
      final creds = await provider.verifyEmailCredentials(
        _emailController.text,
        _passwordController.text,
      );
      if (!mounted) return;

      final verified = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => OtpVerificationScreen(
            identifier: creds.email,
            destinationLabel: creds.email,
            providerLabel: 'Email',
          ),
        ),
      );
      if (verified != true || !mounted) return;

      final success = await provider.login(
        _emailController.text,
        _passwordController.text,
      );

      if (success && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const MainShell()),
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
          _isLoggingIn = false;
        });
      }
    }
  }

  String _displayNameFromEmail(String email) {
    final local = email.split('@').first;
    final cleaned = local
        .replaceAll(RegExp(r'[._\-+]+'), ' ')
        .replaceAll(RegExp(r'\d+'), '')
        .trim();
    if (cleaned.isEmpty) return local;
    return cleaned
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Future<void> _signInWithSocial(String providerName, String domainHint) async {
    final provider = Provider.of<MedicineProvider>(context, listen: false);
    ({String name, String email})? result;

    // On Android, tapping "Continue with Google" launches the phone's real
    // native Google "Choose an account" picker directly.
    if (providerName == 'Google') {
      final picked = await provider.repository.notifications
          .pickDeviceGoogleAccount();
      if (!mounted) return;
      if (picked.supported) {
        final email = picked.email?.trim();
        if (email == null || email.isEmpty) {
          // User closed/cancelled the system account picker.
          return;
        }
        result = (name: _displayNameFromEmail(email), email: email);
      }
    }

    if (result == null) {
      if (!mounted) return;
      result = await showDialog<({String name, String email})>(
        context: context,
        builder: (ctx) => _SocialSignInDialog(
          providerName: providerName,
          initialName: '$providerName User',
          initialEmail: _emailController.text.trim().isNotEmpty
              ? _emailController.text.trim()
              : 'user@$domainHint',
        ),
      );
    }

    if (result == null || !mounted) return;
    final selectedAccount = result;

    // Require 6-digit OTP verification for every social sign-in method.
    final verified = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => OtpVerificationScreen(
          identifier: '${providerName.toLowerCase()}:${selectedAccount.email}',
          destinationLabel: selectedAccount.email,
          providerLabel: providerName,
        ),
      ),
    );
    if (verified != true || !mounted) return;

    setState(() {
      _isLoggingIn = true;
      _errorMessage = null;
    });

    try {
      final success = await provider.loginWithSocialProvider(
        provider: providerName,
        email: selectedAccount.email,
        name: selectedAccount.name,
      );
      if (success && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const MainShell()),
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
          _isLoggingIn = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/logo.jpg',
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Medicine Reminder App',
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Welcome back! Please login to your account.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: theme.colorScheme.error.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: TextStyle(color: theme.colorScheme.onSurface),
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!_emailRegex.hasMatch(value.trim())) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    style: TextStyle(color: theme.colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outlined),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                        );
                      },
                      child: const Text('Forgot Password?'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoggingIn ? null : _submit,
                      child: _isLoggingIn
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  theme.colorScheme.brightness == Brightness.light
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            )
                          : const Text('Login'),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Divider
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Or continue with',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Social Sign In Options
                  Column(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _isLoggingIn
                            ? null
                            : () => _signInWithSocial('Google', 'gmail.com'),
                        icon: const Icon(Icons.g_mobiledata, size: 28),
                        label: const Text('Continue with Google'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _isLoggingIn
                            ? null
                            : () => _signInWithSocial('Facebook', 'facebook.com'),
                        icon: const Icon(Icons.facebook, size: 22),
                        label: const Text('Continue with Facebook'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _isLoggingIn
                            ? null
                            : () => _signInWithSocial('X', 'x.com'),
                        icon: const Padding(
                          padding: EdgeInsets.only(right: 4.0),
                          child: Text('X', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        ),
                        label: const Text('Continue with X'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _isLoggingIn
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (context) => const MobileLoginScreen()),
                                );
                              },
                        icon: const Icon(Icons.phone_android_outlined, size: 20),
                        label: const Text('Continue with Mobile'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          side: BorderSide(color: theme.colorScheme.primary, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const RegisterScreen()),
                          );
                        },
                        child: Text(
                          'Register',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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

class _SocialSignInDialog extends StatefulWidget {
  final String providerName;
  final String initialName;
  final String initialEmail;

  const _SocialSignInDialog({
    required this.providerName,
    required this.initialName,
    required this.initialEmail,
  });

  @override
  State<_SocialSignInDialog> createState() => _SocialSignInDialogState();
}

class _SocialSignInDialogState extends State<_SocialSignInDialog> {
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  List<SavedAccount> _savedAccounts = [];
  bool _loadingAccounts = true;
  bool _showAddForm = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    final provider = Provider.of<MedicineProvider>(context, listen: false);
    final accounts = await provider.getSavedAccounts(
      provider: widget.providerName,
    );
    if (!mounted) return;
    setState(() {
      _savedAccounts = accounts;
      _loadingAccounts = false;
      _showAddForm = accounts.isEmpty;
    });
  }

  Future<void> _removeAccount(SavedAccount account) async {
    final provider = Provider.of<MedicineProvider>(context, listen: false);
    await provider.removeSavedAccount(account.identifier);
    await _loadAccounts();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Color _avatarColor(String seed) {
    const palette = [
      Color(0xFFB85C38),
      Color(0xFF2E6F95),
      Color(0xFF4A7C59),
      Color(0xFF7B5EA7),
      Color(0xFFC27D38),
    ];
    return palette[seed.hashCode.abs() % palette.length];
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.account_circle_outlined, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _showAddForm
                  ? 'Continue with ${widget.providerName}'
                  : 'Choose a ${widget.providerName} account',
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: _loadingAccounts
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'to continue to Medicine Reminder',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!_showAddForm && _savedAccounts.isNotEmpty) ...[
                    ..._savedAccounts.map(
                      (account) => Material(
                        color: Colors.transparent,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          leading: CircleAvatar(
                            backgroundColor: _avatarColor(account.identifier),
                            child: Text(
                              _initials(account.name),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            account.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(account.identifier),
                          trailing: IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            tooltip: 'Remove account',
                            onPressed: () => _removeAccount(account),
                          ),
                          onTap: () => Navigator.pop(
                            context,
                            (name: account.name, email: account.identifier),
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 16),
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Icon(
                            Icons.person_add_alt_1_outlined,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                        ),
                        title: const Text(
                          'Use another account',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        onTap: () {
                          setState(() {
                            _nameController.clear();
                            _emailController.clear();
                            _showAddForm = true;
                          });
                        },
                      ),
                    ),
                  ] else ...[
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Each account keeps its own completely separate medicines, reminders, and progress on this device.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Display Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a display name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: '${widget.providerName} Email',
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter your email address';
                              }
                              if (!_emailRegex.hasMatch(value.trim())) {
                                return 'Please enter a valid email address';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
      ),
      actions: [
        if (_showAddForm && _savedAccounts.isNotEmpty)
          TextButton(
            onPressed: () => setState(() => _showAddForm = false),
            child: const Text('Back'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        if (_showAddForm)
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                Navigator.pop(
                  context,
                  (
                    name: _nameController.text.trim(),
                    email: _emailController.text.trim(),
                  ),
                );
              }
            },
            child: const Text('Continue'),
          ),
      ],
    );
  }
}
